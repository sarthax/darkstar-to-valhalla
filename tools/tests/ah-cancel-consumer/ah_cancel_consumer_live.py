"""AH-TXN-1C live runtime qualification runner (disposable MariaDB).

DEFAULT = PLAN ONLY. Starts a private throwaway MariaDB (own datadir, loopback ports, generated credentials, synthetic
tables), a fault-injection proxy on the LEDGER connection only, and an independent observer. The test inventory adapter
uses a separate direct connection to synthetic MyISAM tables, so the proxy log proves the ledger never touches them.

  py -3 ah_cancel_consumer_live.py <exe> <out_dir> [--execute-authorized]
"""
import json
import os
import shutil
import socket
import subprocess
import sys
import threading
import time

BIN = r"C:\Program Files\MariaDB 12.3\bin"
DB_PORT, PROXY_PORT = 33917, 33918
LOCK_WAIT_S = 4
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
SQL_DRAFT = os.path.join(REPO, "sql", "slices", "ah-cancel-consumer", "ah_cancel_return_v2.sql")
INST = os.path.join(REPO, "tmp", "ah-cancel-consumer-live")

SCENARIOS = [
    "R00 admission: healthy admits; MyISAM ledger, NOT NULL grant_slot and signed claim_token are refused before any write",
    "R01 grant: claim, attempt record (state 2 seen by the adapter), one MyISAM inventory row + receipt, state 3; repeat is AlreadyGranted, no second row",
    "R02 precheck refusal leaves state 0 and calls no grant; full bag revalidated inside grant -> NotGranted, back to 0, later grant once",
    "R03 claim COMMIT durable but acknowledgement lost: ClaimUnknown, adapter never called; recover releases; one later grant",
    "R04 attempt record: acknowledgement lost (durable) -> confirmed by read, grant once; COMMIT dropped before the server -> AttemptUnconfirmed, adapter never called, recover releases",
    "R05 granted-record COMMIT acknowledgement lost: reconciled to Granted by a fresh read, one row",
    "R06 process dies after write+receipt: state 2; recover with operation receipt -> CompletedFromEvidence, no regrant",
    "R07 dies between inventory write and receipt: no evidence -> MarkedUncertain; matching inventory row ignored; deliver Blocked; no regrant",
    "R08 dies before any write: no evidence -> MarkedUncertain (conservative); deliver Blocked; no regrant",
    "R09 two competing consumers: exactly one grant, one inventory row",
    "R10 every scenario: proxy log never names char_inventory/grant_receipt/delivery_box; delivery_box checksum unchanged; cleanup receipt",
]

if "--execute-authorized" not in sys.argv:
    print("PLAN ONLY (nothing started). Scenarios:")
    for s in SCENARIOS:
        print(" -", s)
    print("Instance: %s on 127.0.0.1:%d (proxy %d), innodb_lock_wait_timeout=%ds, deleted at the end." % (INST, DB_PORT, PROXY_PORT, LOCK_WAIT_S))
    sys.exit(0)

import mysql.connector  # noqa: E402

EXE, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
PW = "q" + __import__("hashlib").sha256(os.urandom(32)).hexdigest()[:20]  # never written to evidence
DB, BAD, BADCOL, BADTOK = "ahq_synth", "ahq_bad", "ahq_badcol", "ahq_badtok"


# ------------------------------------------------------------------ proxy
class Proxy:
    def __init__(self):
        self.lock = threading.Lock()
        self.conns = {}
        self.next_id = 1
        self.mode = None            # (name, arg) one-shot
        self.log = []
        self.held = threading.Event()
        self.release_evt = threading.Event()
        self.orphans = {}           # cid -> (server_sock, commit_packet)
        self.srv = socket.socket()
        self.srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self.srv.bind(("127.0.0.1", PROXY_PORT))
        self.srv.listen(16)
        threading.Thread(target=self.accept, daemon=True).start()

    def arm(self, name, arg=None):
        self.held.clear()
        self.release_evt.clear()
        self.mode = (name, arg)

    def note(self, s):
        with self.lock:
            self.log.append("%.3f %s" % (time.time(), s))

    def accept(self):
        while True:
            try:
                c, _ = self.srv.accept()
            except OSError:
                return
            s = socket.create_connection(("127.0.0.1", DB_PORT))
            with self.lock:
                cid = self.next_id
                self.next_id += 1
                self.conns[cid] = (c, s)
            self.note("conn %d open" % cid)
            st = {"suppress": False, "orphan": False}
            threading.Thread(target=self.c2s, args=(cid, c, s, st), daemon=True).start()
            threading.Thread(target=self.s2c, args=(cid, c, s, st), daemon=True).start()

    def close(self, cid, why):
        with self.lock:
            pair = self.conns.pop(cid, None)
        if pair:
            for x in pair:
                try:
                    x.shutdown(socket.SHUT_RDWR)
                except OSError:
                    pass
                x.close()
            self.note("conn %d closed (%s)" % (cid, why))

    def release_hold(self):
        self.release_evt.set()

    def release_orphan(self, commit):
        for cid, (s, pkt) in list(self.orphans.items()):
            if commit:
                self.note("orphan conn %d: COMMIT delivered to server" % cid)
                s.sendall(pkt)
                time.sleep(0.5)
            else:
                self.note("orphan conn %d: server side closed (rollback)" % cid)
            try:
                s.close()
            except OSError:
                pass
            self.orphans.pop(cid, None)

    def c2s(self, cid, c, s, st):
        buf = b""
        try:
            while True:
                d = c.recv(65536)
                if not d:
                    break
                buf += d
                while len(buf) >= 4:
                    n = buf[0] | buf[1] << 8 | buf[2] << 16
                    if len(buf) < 4 + n:
                        break
                    pkt, buf = buf[: 4 + n], buf[4 + n:]
                    seq, payload = pkt[3], pkt[4:]
                    if seq == 0 and payload[:1] == b"\x03":
                        text = payload[1:].decode("utf8", "replace")
                        self.note("conn %d q: %s" % (cid, text))
                        mode = self.mode
                        if mode and mode[0] == "cut_on" and text.startswith(mode[1]):
                            self.mode = None
                            self.note("conn %d CUT before forwarding %s" % (cid, mode[1]))
                            self.close(cid, "fault cut_on")
                            return
                        if text.upper().startswith("COMMIT") and mode and mode[0] != "cut_on" and mode[1]:
                            self.mode = (mode[0], mode[1] - 1)   # let this many COMMITs through first
                            mode = None
                        if text.upper().startswith("COMMIT") and mode:
                            self.mode = None
                            if mode[0] == "drop_before":
                                self.note("conn %d COMMIT dropped before forwarding" % cid)
                                self.close(cid, "fault drop_before")
                                return
                            if mode[0] == "lost_ack":
                                st["suppress"] = True
                                self.note("conn %d COMMIT forwarded, ack will be suppressed" % cid)
                            elif mode[0] == "hold_commit":
                                self.note("conn %d COMMIT held" % cid)
                                self.held.set()
                                self.release_evt.wait(60)
                                self.note("conn %d COMMIT released" % cid)
                            elif mode[0] == "orphan_commit":
                                st["orphan"] = True
                                with self.lock:
                                    self.conns.pop(cid, None)
                                self.orphans[cid] = (s, pkt)
                                self.note("conn %d COMMIT withheld; client side closed, server transaction left open" % cid)
                                try:
                                    c.shutdown(socket.SHUT_RDWR)
                                except OSError:
                                    pass
                                c.close()
                                return
                    elif seq == 0 and payload[:1] == b"\x01":
                        self.note("conn %d quit" % cid)
                    s.sendall(pkt)
        except OSError:
            pass
        if not st["orphan"]:
            self.close(cid, "client eof")

    def s2c(self, cid, c, s, st):
        try:
            while True:
                d = s.recv(65536)
                if not d:
                    break
                if st["orphan"]:
                    continue  # reply to the delivered orphan COMMIT: discarded
                if st["suppress"]:
                    self.note("conn %d server reply suppressed (%d bytes)" % (cid, len(d)))
                    self.close(cid, "fault lost_ack")
                    return
                c.sendall(d)
        except OSError:
            pass
        if not st["orphan"]:
            self.close(cid, "server eof")


# ------------------------------------------------------------------ instance
SERVER = None


def init_sql():
    draft = "\n".join(l.split("--")[0] for l in open(SQL_DRAFT, encoding="utf8").read().splitlines())  # init-file is flattened
    bad = draft.replace("ENGINE=InnoDB", "ENGINE=MyISAM")
    badcol = draft.replace("`grant_slot`  smallint(5) unsigned NULL", "`grant_slot`  smallint(5) unsigned NOT NULL DEFAULT 0")
    badtok = draft.replace("`claim_token` bigint(20) unsigned NULL", "`claim_token` bigint(20) NULL")
    assert badcol != draft and badtok != draft and bad != draft
    sent = """CREATE TABLE `char_inventory` (charid int unsigned NOT NULL, location tinyint unsigned NOT NULL,
  slot tinyint unsigned NOT NULL, itemId smallint unsigned NOT NULL, quantity int unsigned NOT NULL,
  PRIMARY KEY (charid, location, slot)) ENGINE=MyISAM;
CREATE TABLE `delivery_box` (charid int unsigned NOT NULL, box tinyint unsigned NOT NULL, slot smallint unsigned NOT NULL,
  itemid smallint unsigned NOT NULL, quantity int unsigned NOT NULL, PRIMARY KEY (charid, box, slot)) ENGINE=MyISAM;
INSERT INTO delivery_box VALUES (1,1,8,65535,500),(2,1,8,65535,100);
CREATE TABLE `grant_receipt` (claim_token bigint unsigned NOT NULL, listing_id int unsigned NOT NULL, charid int unsigned NOT NULL,
  slot int unsigned NOT NULL, PRIMARY KEY (claim_token)) ENGINE=MyISAM;"""
    out = ["CREATE DATABASE %s; CREATE DATABASE %s; CREATE DATABASE %s; CREATE DATABASE %s;" % (DB, BAD, BADCOL, BADTOK),
           "CREATE USER 'ahq'@'127.0.0.1' IDENTIFIED VIA mysql_native_password USING PASSWORD('%s'); CREATE USER 'ahq_obs'@'127.0.0.1' IDENTIFIED VIA mysql_native_password USING PASSWORD('%s');" % (PW, PW)]
    for d in (DB, BAD, BADCOL, BADTOK):
        out.append("GRANT SELECT,INSERT,UPDATE,DELETE ON %s.* TO 'ahq'@'127.0.0.1';" % d)
    out.append("GRANT SELECT ON %s.* TO 'ahq_obs'@'127.0.0.1';" % DB)
    out += ["USE %s;" % DB, draft, sent, "USE %s;" % BAD, bad, "USE %s;" % BADCOL, badcol, "USE %s;" % BADTOK, badtok]
    return "\n".join(out)


def start_instance():
    global SERVER
    assert not os.path.exists(INST), "instance dir already exists: refuse to reuse"
    os.makedirs(INST)
    data = os.path.join(INST, "data")
    subprocess.run([os.path.join(BIN, "mariadb-install-db.exe"), "--datadir=" + data, "--port=%d" % DB_PORT,
                    "--password=" + PW + "_root"], check=True, stdout=subprocess.DEVNULL)
    initf = os.path.join(INST, "init.sql")
    stmts_ = [" ".join(s.split()) + ";" for s in init_sql().split(";") if s.strip()]
    open(initf, "w", encoding="utf8").write("\n".join(stmts_) + "\n")  # init-file: one statement per line
    SERVER = subprocess.Popen([os.path.join(BIN, "mariadbd.exe"), "--no-defaults", "--datadir=" + data, "--port=%d" % DB_PORT,
                               "--bind-address=127.0.0.1", "--skip-name-resolve", "--init-file=" + initf,
                               "--default-storage-engine=InnoDB", "--innodb-lock-wait-timeout=%d" % LOCK_WAIT_S, "--console"],
                              stdout=open(os.path.join(INST, "server.log"), "w"), stderr=subprocess.STDOUT)
    for _ in range(60):
        try:
            socket.create_connection(("127.0.0.1", DB_PORT), 1).close()
            break
        except OSError:
            time.sleep(1)
    else:
        raise RuntimeError("instance did not start")
    time.sleep(1)


def stop_and_clean():
    receipt = {}
    try:  # keep the server log as evidence before the instance is deleted
        shutil.copy(os.path.join(INST, "server.log"), os.path.join(OUT, "server.log"))
    except OSError:
        pass
    if SERVER:
        receipt["server_pid"] = SERVER.pid
        SERVER.terminate()
        try:
            SERVER.wait(30)
        except Exception:
            SERVER.kill()
    time.sleep(1)
    for _ in range(5):
        shutil.rmtree(INST, ignore_errors=True)
        if not os.path.exists(INST):
            break
        time.sleep(1)
    receipt["instance_dir_removed"] = not os.path.exists(INST)
    for port in (DB_PORT, PROXY_PORT):
        try:
            socket.create_connection(("127.0.0.1", port), 0.5).close()
            receipt["port_%d_closed" % port] = False
        except OSError:
            receipt["port_%d_closed" % port] = True
    return receipt


# ------------------------------------------------------------------ helpers
def conn(user, db=DB, autocommit=True):
    return mysql.connector.connect(host="127.0.0.1", port=DB_PORT, user=user, password=PW, database=db, autocommit=autocommit,
                                   auth_plugin="mysql_native_password", use_pure=True)



# ------------------------------------------------------------------ fixtures and helpers
LEDGER = [  # listing, seller, item, stack, price
    (100, 1, 5000, 0, 5000), (101, 1, 5001, 0, 5000), (102, 2, 5002, 1, 777), (103, 3, 5003, 0, 300), (104, 3, 5004, 0, 300),
]
INV_SEED = [(1, 0, 1, 4096, 3), (2, 0, 0, 65535, 777), (3, 0, 0, 65535, 42)]


def reset():
    w = conn("ahq")
    c = w.cursor()
    c.execute("DELETE FROM ah_cancel_return")
    c.execute("DELETE FROM char_inventory")
    c.execute("DELETE FROM grant_receipt")
    for r in INV_SEED:
        c.execute("INSERT INTO char_inventory VALUES (%s,%s,%s,%s,%s)", r)
    for lid, seller, item, stack, price in LEDGER:
        c.execute("INSERT INTO ah_cancel_return (listing_id,seller,itemid,stack,price,listed_at,state,created_at,updated_at) "
                  "VALUES (%s,%s,%s,%s,%s,111,0,UNIX_TIMESTAMP(),UNIX_TIMESTAMP())", (lid, seller, item, stack, price))
    c.close()
    w.close()


def obs(sql, args=()):
    o = conn("ahq_obs")
    c = o.cursor()
    c.execute(sql, args)
    rows = c.fetchall()
    c.close()
    o.close()
    return rows


def state(lid):
    r = obs("SELECT state, IFNULL(claim_token,0), IFNULL(grant_slot,0) FROM ah_cancel_return WHERE listing_id=%s", (lid,))
    return r[0] if r else None


def inv_rows(item):
    return obs("SELECT COUNT(*) FROM char_inventory WHERE itemId=%s", (item,))[0][0]


def receipts():
    return obs("SELECT COUNT(*) FROM grant_receipt")[0][0]


def box_sum():
    return obs("CHECKSUM TABLE delivery_box")[0][1]


results, evidence = [], {}


def check(sc, name, ok, detail=""):
    results.append({"scenario": sc, "check": name, "pass": bool(ok), "detail": str(detail)[:300]})
    print("%s %s/%s %s" % ("PASS" if ok else "FAIL", sc, name, str(detail)[:160]))


class Run:
    def __init__(self, sc, scenario, opts=(), db=DB):
        self.sc, self.facts = sc, []
        self.log0 = len(PX.log)
        self.p = subprocess.Popen([EXE, scenario, str(PROXY_PORT), str(DB_PORT), "ahq", PW, db] + list(opts), stdin=subprocess.PIPE,
                                  stdout=subprocess.PIPE, text=True, cwd=os.path.dirname(os.path.abspath(EXE)))

    def next_sync(self):
        for line in self.p.stdout:
            line = line.strip()
            if line.startswith("FACT "):
                k, _, v = line[5:].partition("=")
                self.facts.append((k, v))
            elif line.startswith("SYNC "):
                return line[5:]
        return None

    def go(self):
        self.p.stdin.write("\n")
        self.p.stdin.flush()

    def finish(self):
        while self.next_sync() is not None:
            self.go()
        self.p.wait(120)
        self.log = PX.log[self.log0:]
        return self

    def f(self, k, nth=0):
        v = [x for kk, x in self.facts if kk == k]
        return v[nth] if nth < len(v) else "<missing>"


def stmts(log, prefix):
    return sum(1 for ln in log if " q: " in ln and ln.split(" q: ", 1)[1].upper().startswith(prefix))


def sentinel_touched(log):
    return [ln for ln in log if " q: " in ln and any(t in ln for t in ("char_inventory", "grant_receipt", "delivery_box"))]


def expect(r, pairs):
    for k, want in pairs:
        got = r.f(k)
        check(r.sc, "fact:" + k, got == want, "got=%s want=%s" % (got, want))


def no_sentinel(sc, base_sum, log):
    check(sc, "ledger_connection_never_names_myisam_tables", not sentinel_touched(log), sentinel_touched(log)[:1])
    check(sc, "delivery_box_unchanged", box_sum() == base_sum)


def opts(**kw):
    return ["%s=%s" % (k, v) for k, v in kw.items()]


def campaign():
    base_sum = box_sum()
    reset()

    # R00 admission
    r = Run("R00", "admit").finish()
    expect(r, [("admit.ok", "true")])
    for sc, db in (("R00-myisam", BAD), ("R00-nullable-slot", BADCOL), ("R00-signed-token", BADTOK)):
        w = conn("ahq", db)
        c = w.cursor()
        c.execute("INSERT INTO ah_cancel_return (listing_id,seller,itemid,stack,price,listed_at,state,created_at,updated_at) VALUES (100,1,5000,0,1,1,0,1,1)")
        c.close()
        w.close()
        r = Run(sc, "deliver", opts(id=100, seller=1, item=5000), db=db).finish()
        expect(r, [("r0.code", "SchemaNotAdmitted")])
        check(sc, "adapter_not_called_and_row_untouched", r.f("adapter.calls") == "<missing>")
        w = conn("ahq", db)
        c = w.cursor()
        c.execute("SELECT state, claim_token FROM ah_cancel_return WHERE listing_id=100")
        row = c.fetchone()
        c.close()
        w.close()
        check(sc, "ledger_row_untouched", row == (0, None), row)
    evidence["R00"] = r.facts

    # R01 grant + repeat
    reset()
    r = Run("R01", "deliver2", opts(id=100, seller=1, item=5000, tag="g")).finish()
    expect(r, [("g0.code", "Granted"), ("g0.state", "3"), ("g1.code", "AlreadyGranted"), ("adapter.ledger_state_at_call", "2")])
    check("R01", "adapter_called_once", [k for k, _ in r.facts].count("adapter.calls") == 1)
    check("R01", "one_inventory_row_one_receipt", inv_rows(5000) == 1 and receipts() == 1)
    s = state(100)
    check("R01", "ledger_state3_with_token", s[0] == 3 and s[1] != 0, s)
    check("R01", "ledger_commits_only_claim_attempt_record", stmts(r.log, "COMMIT") == 3, stmts(r.log, "COMMIT"))
    no_sentinel("R01", base_sum, r.log)
    evidence["R01"] = {"facts": r.facts, "log": r.log}

    # R02 precheck refusal / revalidation
    reset()
    r = Run("R02a", "deliver", opts(id=100, seller=1, item=5000, pre="NoFreeSlot")).finish()
    expect(r, [("r0.code", "PrecheckRefused")])
    check("R02a", "state0_no_claim_no_adapter_call", state(100) == (0, 0, 0) and r.f("adapter.calls") == "<missing>" and stmts(r.log, "COMMIT") == 0, state(100))
    no_sentinel("R02a", base_sum, r.log)
    w = conn("ahq")
    c = w.cursor()
    for slot in range(2, 81):  # fill char 1's bag (slot 1 already occupied by the fixture)
        c.execute("INSERT INTO char_inventory VALUES (1,0,%s,4096,1)", (slot,))
    c.close()
    w.close()
    r = Run("R02b", "deliver", opts(id=100, seller=1, item=5000)).finish()
    expect(r, [("r0.code", "NotGranted")])
    check("R02b", "released_to_pending_nothing_written", state(100) == (0, 0, 0) and inv_rows(5000) == 0 and receipts() == 0, state(100))
    w = conn("ahq")
    c = w.cursor()
    c.execute("DELETE FROM char_inventory WHERE charid=1 AND slot>1")
    c.close()
    w.close()
    r2 = Run("R02c", "deliver", opts(id=100, seller=1, item=5000)).finish()
    expect(r2, [("r0.code", "Granted")])
    check("R02c", "later_grant_once", inv_rows(5000) == 1 and state(100)[0] == 3)
    no_sentinel("R02c", base_sum, r.log + r2.log)

    # R03 claim COMMIT acknowledgement lost
    reset()
    PX.arm("lost_ack", 0)
    r = Run("R03", "deliver", opts(id=100, seller=1, item=5000)).finish()
    expect(r, [("r0.code", "ClaimUnknown")])
    check("R03", "adapter_never_called_claim_durable", r.f("adapter.calls") == "<missing>" and inv_rows(5000) == 0 and state(100)[0] == 1, state(100))
    r2 = Run("R03b", "recover", opts(id=100, seller=1, item=5000, then="deliver")).finish()
    expect(r2, [("r.recover", "ReleasedClaim"), ("r.then.code", "Granted")])
    check("R03b", "one_grant_after_release", inv_rows(5000) == 1 and state(100)[0] == 3)
    no_sentinel("R03", base_sum, r.log + r2.log)
    evidence["R03"] = {"facts": r.facts + r2.facts, "log": r.log + r2.log}

    # R04 attempt record
    reset()
    PX.arm("lost_ack", 1)
    r = Run("R04a", "deliver", opts(id=100, seller=1, item=5000)).finish()
    expect(r, [("r0.code", "Granted"), ("r0.reconciled", "true"), ("adapter.ledger_state_at_call", "2")])
    check("R04a", "durable_attempt_confirmed_by_read_then_one_grant", inv_rows(5000) == 1 and state(100)[0] == 3)
    reset()
    PX.arm("drop_before", 1)
    r = Run("R04b", "deliver", opts(id=100, seller=1, item=5000)).finish()
    expect(r, [("r0.code", "AttemptUnconfirmed")])
    check("R04b", "adapter_never_called_state1", r.f("adapter.calls") == "<missing>" and inv_rows(5000) == 0 and state(100)[0] == 1, state(100))
    r2 = Run("R04c", "recover", opts(id=100, seller=1, item=5000, then="deliver")).finish()
    expect(r2, [("r.recover", "ReleasedClaim"), ("r.then.code", "Granted")])
    check("R04c", "one_grant_after_release", inv_rows(5000) == 1)
    no_sentinel("R04", base_sum, r.log + r2.log)

    # R05 granted-record acknowledgement lost
    reset()
    PX.arm("lost_ack", 2)
    r = Run("R05", "deliver", opts(id=100, seller=1, item=5000)).finish()
    expect(r, [("r0.code", "Granted"), ("r0.reconciled", "true")])
    check("R05", "state3_one_row_adapter_once", state(100)[0] == 3 and inv_rows(5000) == 1 and [k for k, _ in r.facts].count("adapter.calls") == 1)
    no_sentinel("R05", base_sum, r.log)
    evidence["R05"] = {"facts": r.facts, "log": r.log}

    # R06 dies after write + receipt
    reset()
    r = Run("R06", "deliver", opts(id=100, seller=1, item=5000, die="after")).finish()
    check("R06", "died_state2_row_and_receipt", state(100)[0] == 2 and inv_rows(5000) == 1 and receipts() == 1, state(100))
    r2 = Run("R06b", "recover", opts(id=100, seller=1, item=5000, evidence=1, then="deliver")).finish()
    expect(r2, [("r.recover", "CompletedFromEvidence"), ("r.then.code", "AlreadyGranted")])
    check("R06b", "completed_without_regrant", state(100)[0] == 3 and inv_rows(5000) == 1 and receipts() == 1)
    no_sentinel("R06", base_sum, r.log + r2.log)
    evidence["R06"] = {"facts": r.facts + r2.facts}

    # R07 dies between inventory write and receipt
    reset()
    r = Run("R07", "deliver", opts(id=100, seller=1, item=5000, die="mid")).finish()
    check("R07", "died_state2_row_no_receipt", state(100)[0] == 2 and inv_rows(5000) == 1 and receipts() == 0, state(100))
    r2 = Run("R07b", "recover", opts(id=100, seller=1, item=5000, evidence=1, then="deliver")).finish()
    expect(r2, [("r.recover", "MarkedUncertain"), ("r.then.code", "Blocked")])
    check("R07b", "matching_row_ignored_no_regrant", state(100)[0] == 4 and inv_rows(5000) == 1 and receipts() == 0)
    no_sentinel("R07", base_sum, r.log + r2.log)

    # R08 dies before any write
    reset()
    r = Run("R08", "deliver", opts(id=100, seller=1, item=5000, die="before")).finish()
    check("R08", "died_state2_nothing_written", state(100)[0] == 2 and inv_rows(5000) == 0, state(100))
    r2 = Run("R08b", "recover", opts(id=100, seller=1, item=5000, evidence=1, then="deliver")).finish()
    expect(r2, [("r.recover", "MarkedUncertain"), ("r.then.code", "Blocked")])
    check("R08b", "conservative_quarantine_no_regrant", state(100)[0] == 4 and inv_rows(5000) == 0)
    no_sentinel("R08", base_sum, r.log + r2.log)

    # R09 competing consumers
    reset()
    a = Run("R09a", "deliver_sync", opts(id=100, seller=1, item=5000, tag="a"))
    b = Run("R09b", "deliver_sync", opts(id=100, seller=1, item=5000, tag="b"))
    check("R09", "both_ready", a.next_sync() == "READY" and b.next_sync() == "READY")
    a.go()
    b.go()
    a.finish()
    b.finish()
    codes = sorted([a.f("a.code"), b.f("b.code")])
    check("R09", "exactly_one_granted", codes.count("Granted") == 1 and all(c in ("Granted", "Busy", "ClaimLost", "AlreadyGranted", "ClaimUnknown") for c in codes), codes)
    check("R09", "one_inventory_row_state3", inv_rows(5000) == 1 and state(100)[0] == 3)
    no_sentinel("R09", base_sum, a.log + b.log)
    evidence["R09"] = {"codes": codes}


PX = None
try:
    start_instance()
    PX = Proxy()
    campaign()
finally:
    if PX:
        try:
            PX.srv.close()
        except OSError:
            pass
    cleanup = stop_and_clean()
    check("R10", "instance_dir_removed", cleanup.get("instance_dir_removed"))
    check("R10", "ports_closed", cleanup.get("port_%d_closed" % DB_PORT) and cleanup.get("port_%d_closed" % PROXY_PORT), cleanup)
    summary = {"passed": sum(x["pass"] for x in results), "failed": sum(not x["pass"] for x in results), "total": len(results)}
    json.dump({"summary": summary, "results": results, "cleanup": cleanup, "evidence": evidence, "proxy_full_log": PX.log if PX else []},
              open(os.path.join(OUT, "live-results.json"), "w"), indent=1, default=str)
    print("SUMMARY", summary)
sys.exit(1 if summary["failed"] else 0)
