"""AH-TXN-1B live runtime qualification runner (disposable MariaDB).

DEFAULT = PLAN ONLY: prints what would run and touches nothing. The campaign starts a throwaway
MariaDB instance only with --execute-authorized (owner authorization is required first).

Reuses the AH-TXN-1A approach: private instance (own datadir, loopback port, generated
restricted users, synthetic tables), a loopback fault-injection proxy between the client and the
instance, an independent read-only observer (mysql.connector), proxy statement log as no-replay
evidence, and an explicit cleanup receipt. The proxy class is a trimmed copy (sql_live_qual.py is a
script, not a module) with modes added for this campaign.

  py -3 ah_cancel_live.py <exe> <out_dir> [--execute-authorized]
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
SQL_DRAFT = os.path.join(REPO, "sql", "slices", "ah-cancel-txn", "ah_cancel_return.sql")
INST = os.path.join(REPO, "tmp", "ah-cancel-live")

SCENARIOS = [
    "S00 admission: healthy schema admits; unsuitable schema (MyISAM auction_house) is refused by admit, cancel and reconcile, nothing mutated, guard kept",
    "S01 atomic: COMMIT held at the proxy; observer sees no entitlement and the listing still present; after release both change together, one INSERT/DELETE/COMMIT",
    "S02 arbitration, cancel first: purchase UPDATE blocks on the cancelling transaction, then affects 0 rows; entitlement exists, no sale",
    "S03 arbitration, purchase first: cancel refused as Sold, no entitlement",
    "S04 repeated cancel (same repository): Committed then AlreadyCancelled, one entitlement",
    "S05 concurrent duplicate cancel (two processes): one Committed, one AlreadyCancelled, one entitlement",
    "S06 connection loss before commit (cut at DELETE): NoChange, DB unchanged, locks released (explicit new attempt commits); COMMIT dropped before the server: Unknown->NotCommitted, DB unchanged",
    "S07 durable commit with suppressed acknowledgement: Committed via fresh-session reconcile, one COMMIT, one entitlement",
    "S08 old session in flight (orphaned server transaction) then repository recreation: guard survives failed reconcile; released-as-commit -> Committed then AlreadyCancelled; released-as-rollback -> NotCommitted then Committed",
    "S09 every scenario: MyISAM char_inventory/delivery_box checksums and rows unchanged, no statement names them; isolation, port and datadir cleanup receipt",
]

if "--execute-authorized" not in sys.argv:
    print("PLAN ONLY (nothing started). Scenarios:")
    for s in SCENARIOS:
        print(" -", s)
    print("Instance: %s on 127.0.0.1:%d (proxy %d), innodb_lock_wait_timeout=%ds, deleted at the end." % (INST, DB_PORT, PROXY_PORT, LOCK_WAIT_S))
    sys.exit(0)

import mysql.connector  # noqa: E402  (only needed for the real campaign)

EXE, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
PW = "q" + __import__("hashlib").sha256(os.urandom(32)).hexdigest()[:20]  # never written to evidence
DB, BAD = "ahq_synth", "ahq_bad"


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
    draft = "\n".join(l.split("--")[0] for l in open(SQL_DRAFT, encoding="utf8").read().splitlines())  # strip -- comments (init-file is flattened)
    ah = """CREATE TABLE `auction_house` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT, `itemid` smallint(5) unsigned NOT NULL DEFAULT 0,
  `stack` tinyint(1) unsigned NOT NULL DEFAULT 0, `seller` int(10) unsigned NOT NULL DEFAULT 0,
  `seller_name` varchar(15) DEFAULT NULL, `date` int(10) unsigned NOT NULL DEFAULT 0,
  `price` int(10) unsigned NOT NULL DEFAULT 0, `buyer_name` varchar(15) DEFAULT NULL,
  `sale` int(10) unsigned NOT NULL DEFAULT 0, `sell_date` int(10) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`), KEY `itemid` (`itemid`)) ENGINE=%s DEFAULT CHARSET=utf8mb3;"""
    inv = """CREATE TABLE `char_inventory` (charid int unsigned NOT NULL, location tinyint unsigned NOT NULL,
  slot tinyint unsigned NOT NULL, itemId smallint unsigned NOT NULL, quantity int unsigned NOT NULL,
  PRIMARY KEY (charid, location, slot)) ENGINE=MyISAM;
INSERT INTO char_inventory VALUES (1,0,0,65535,123456),(1,0,1,4096,3),(2,0,0,65535,777),(3,0,0,65535,42);
CREATE TABLE `delivery_box` (charid int unsigned NOT NULL, box tinyint unsigned NOT NULL, slot smallint unsigned NOT NULL,
  itemid smallint unsigned NOT NULL, quantity int unsigned NOT NULL, PRIMARY KEY (charid, box, slot)) ENGINE=MyISAM;
INSERT INTO delivery_box VALUES (1,1,8,65535,500),(2,1,8,65535,100);"""
    return "\n".join([
        "CREATE DATABASE %s; CREATE DATABASE %s;" % (DB, BAD),
        "CREATE USER 'ahq'@'127.0.0.1' IDENTIFIED VIA mysql_native_password USING PASSWORD('%s'); CREATE USER 'ahq_obs'@'127.0.0.1' IDENTIFIED VIA mysql_native_password USING PASSWORD('%s');" % (PW, PW),
        "GRANT SELECT,INSERT,UPDATE,DELETE ON %s.* TO 'ahq'@'127.0.0.1';" % DB,
        "GRANT SELECT,INSERT,UPDATE,DELETE ON %s.* TO 'ahq'@'127.0.0.1';" % BAD,
        "GRANT SELECT ON %s.* TO 'ahq_obs'@'127.0.0.1';" % DB,
        "USE %s;" % DB, ah % "InnoDB", draft, inv,
        "USE %s;" % BAD, ah % "MyISAM", draft,
    ])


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


SEED = [  # id, seller, itemid, stack, price, sale, date
    (100, 1, 4096, 0, 5000, 0, 111), (101, 1, 4096, 0, 5000, 0, 112), (102, 2, 8192, 1, 777, 0, 113),
    (103, 1, 5, 0, 10, 10, 114), (104, 3, 9001, 0, 300, 0, 115), (105, 3, 9002, 0, 400, 0, 116),
]


def reset():
    w = conn("ahq")
    c = w.cursor()
    c.execute("DELETE FROM ah_cancel_return")
    c.execute("DELETE FROM auction_house")
    for r in SEED:
        c.execute("INSERT INTO auction_house (id,seller,itemid,stack,price,sale,date) VALUES (%s,%s,%s,%s,%s,%s,%s)", r)
    c.close()
    w.close()


def snap():
    o = conn("ahq_obs")
    c = o.cursor()
    c.execute("SELECT id,seller,itemid,stack,price,sale FROM auction_house ORDER BY id")
    ah = [list(x) for x in c.fetchall()]
    c.execute("SELECT listing_id,seller,itemid,stack,price,listed_at,state FROM ah_cancel_return ORDER BY listing_id")
    ent = [list(x) for x in c.fetchall()]
    c.execute("CHECKSUM TABLE char_inventory, delivery_box")
    sums = [list(x) for x in c.fetchall()]
    c.execute("SELECT * FROM char_inventory ORDER BY charid,location,slot")
    inv = [list(x) for x in c.fetchall()]
    c.execute("SELECT * FROM delivery_box ORDER BY charid,box,slot")
    box = [list(x) for x in c.fetchall()]
    c.close()
    o.close()
    return {"ah": ah, "ent": ent, "sums": sums, "inv": inv, "box": box}


def listing(s, i):
    return next((r for r in s["ah"] if r[0] == i), None)


PURCHASE = ("UPDATE auction_house SET buyer_name='buyer', sale=price, sell_date=UNIX_TIMESTAMP() "
            "WHERE itemid=%d AND buyer_name IS NULL AND stack=%d AND price<=%d ORDER BY price LIMIT 1")


def purchase(item, stack, price, box):
    w = conn("ahq")
    c = w.cursor()
    c.execute("SET SESSION innodb_lock_wait_timeout=20")
    t0 = time.time()
    try:
        c.execute(PURCHASE % (item, stack, price))
        box.update(rows=c.rowcount, err=None)
    except mysql.connector.Error as e:
        box.update(rows=None, err=str(e)[:80])
    box["secs"] = time.time() - t0
    c.close()
    w.close()


results, evidence = [], {}


def check(sc, name, ok, detail=""):
    results.append({"scenario": sc, "check": name, "pass": bool(ok), "detail": str(detail)[:300]})
    print("%s %s/%s %s" % ("PASS" if ok else "FAIL", sc, name, str(detail)[:160]))


class Run:
    def __init__(self, sc, scenario, args=(), db=DB, proxy_on=True, log_from=None):
        self.sc, self.facts = sc, []
        self.log0 = len(PX.log)
        port = PROXY_PORT if proxy_on else DB_PORT
        self.p = subprocess.Popen([EXE, scenario, str(port), "ahq", PW, db] + [str(a) for a in args], stdin=subprocess.PIPE,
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


def touched_sentinel(log):
    return [ln for ln in log if " q: " in ln and ("char_inventory" in ln or "delivery_box" in ln)]


def expect(r, pairs):
    for k, want in pairs:
        got = r.f(k)
        check(r.sc, "fact:" + k, got == want, "got=%s want=%s" % (got, want))


def sentinel_ok(sc, base, after, log):
    check(sc, "myisam_sentinel_unchanged", base["sums"] == after["sums"] and base["inv"] == after["inv"] and base["box"] == after["box"])
    check(sc, "no_statement_names_inventory_or_delivery", not touched_sentinel(log), touched_sentinel(log)[:2])


def hold_run(sc, scenario, args):
    PX.arm("hold_commit")
    r = Run(sc, scenario, args)
    check(sc, "commit_reached_proxy_and_held", PX.held.wait(30))
    return r


def campaign():
    reset()
    base = snap()
    evidence["baseline"] = base

    # S00 admission
    r = Run("S00", "admit").finish()
    expect(r, [("admit.ok", "true")])
    reset()
    r = Run("S00", "bad_schema", [100], db=BAD)
    r.finish()
    expect(r, [("admit.ok", "false"), ("cancel.outcome", "NoChange"), ("cancel.reason", "SchemaNotAdmitted"),
               ("reconcile.outcome", "Unknown"), ("reconcile.reason", "SchemaNotAdmitted"), ("reconcile.unresolved", "true")])
    check("S00", "bad_schema_nothing_mutated", stmts(r.log, "INSERT") == 0 and stmts(r.log, "DELETE") == 0 and stmts(r.log, "COMMIT") == 0)
    evidence["S00"] = {"facts": r.facts, "log": r.log}

    # S01 atomic
    reset()
    r = hold_run("S01", "cancel", [100])
    mid = snap()
    check("S01", "observer_sees_neither_change_before_commit", listing(mid, 100) is not None and mid["ent"] == [], mid["ent"])
    PX.release_hold()
    r.finish()
    after = snap()
    expect(r, [("cancel.outcome", "Committed"), ("cancel.reason", "None")])
    check("S01", "both_changes_visible_together", listing(after, 100) is None and after["ent"] == [[100, 1, 4096, 0, 5000, 111, 0]], after["ent"])
    check("S01", "other_listing_untouched", listing(after, 101) is not None)
    check("S01", "one_insert_one_delete_one_commit", (stmts(r.log, "INSERT INTO AH_CANCEL_RETURN"), stmts(r.log, "DELETE FROM AUCTION_HOUSE"), stmts(r.log, "COMMIT")) == (1, 1, 1))
    sentinel_ok("S01", base, after, r.log)
    evidence["S01"] = {"mid": mid, "after": after, "facts": r.facts, "log": r.log}

    # S02 arbitration, cancel first
    reset()
    r = hold_run("S02", "cancel", [102])
    box = {}
    t = threading.Thread(target=purchase, args=(8192, 1, 777, box))
    t.start()
    time.sleep(1.5)
    check("S02", "purchase_blocked_while_cancel_holds_row", t.is_alive())
    PX.release_hold()
    r.finish()
    t.join(30)
    after = snap()
    expect(r, [("cancel.outcome", "Committed")])
    check("S02", "purchase_affected_zero_rows", box.get("rows") == 0 and box.get("err") is None, box)
    check("S02", "entitlement_exists_listing_gone_no_sale", after["ent"] and listing(after, 102) is None and all(x[5] in (0, 10) for x in after["ah"]), after["ah"])
    sentinel_ok("S02", base, after, r.log)
    evidence["S02"] = {"purchase": box, "after": after, "facts": r.facts, "log": r.log}

    # S03 arbitration, purchase first
    reset()
    box = {}
    purchase(9001, 0, 300, box)
    check("S03", "purchase_claimed_row", box.get("rows") == 1, box)
    r = Run("S03", "cancel", [104]).finish()
    after = snap()
    expect(r, [("cancel.outcome", "NoChange"), ("cancel.reason", "Sold")])
    check("S03", "no_entitlement_listing_sold", after["ent"] == [] and listing(after, 104)[5] == 300, after["ah"])
    check("S03", "no_write_statement_sent", stmts(r.log, "INSERT") == 0 and stmts(r.log, "DELETE") == 0)
    sentinel_ok("S03", base, after, r.log)
    evidence["S03"] = {"after": after, "facts": r.facts, "log": r.log}

    # S04 repeated cancel
    reset()
    r = Run("S04", "cancel2", [100]).finish()
    after = snap()
    expect(r, [("first.outcome", "Committed"), ("second.outcome", "AlreadyCancelled")])
    check("S04", "one_entitlement_one_write_pair", len(after["ent"]) == 1 and stmts(r.log, "INSERT INTO AH_CANCEL_RETURN") == 1 and stmts(r.log, "DELETE FROM AUCTION_HOUSE") == 1)
    sentinel_ok("S04", base, after, r.log)
    evidence["S04"] = {"after": after, "facts": r.facts, "log": r.log}

    # S05 concurrent duplicate cancel
    reset()
    r1 = hold_run("S05", "cancel", [100])
    r2 = Run("S05", "cancel", [100])
    time.sleep(1.5)
    check("S05", "second_cancel_waits_on_first", r2.p.poll() is None)
    PX.release_hold()
    r1.finish()
    r2.finish()
    after = snap()
    got = sorted([r1.f("cancel.outcome"), r2.f("cancel.outcome")])
    check("S05", "one_committed_one_already_cancelled", got == ["AlreadyCancelled", "Committed"], got)
    check("S05", "single_entitlement", len(after["ent"]) == 1 and listing(after, 100) is None, after["ent"])
    sentinel_ok("S05", base, after, r1.log)
    evidence["S05"] = {"after": after, "facts": [r1.facts, r2.facts], "log": r1.log}

    # S06 connection loss before commit
    reset()
    PX.arm("cut_on", "DELETE")
    r = Run("S06a", "cancel", [100]).finish()
    mid = snap()
    expect(r, [("cancel.outcome", "NoChange"), ("cancel.reason", "StatementFailed")])
    check("S06a", "db_unchanged_after_cut", mid["ent"] == [] and listing(mid, 100) is not None and mid["ah"] == base["ah"])
    check("S06a", "no_commit_sent_no_replay", stmts(r.log, "COMMIT") == 0 and stmts(r.log, "INSERT INTO AH_CANCEL_RETURN") == 1)
    time.sleep(1)
    r = Run("S06a", "cancel", [100]).finish()
    expect(r, [("cancel.outcome", "Committed")])
    check("S06a", "locks_were_released_new_attempt_commits", len(snap()["ent"]) == 1)
    reset()
    PX.arm("drop_before")
    r = Run("S06b", "cancel", [101]).finish()
    after = snap()
    expect(r, [("cancel.outcome", "NoChange"), ("cancel.reason", "NotCommitted"), ("cancel.reconciled", "true"), ("cancel.unresolved", "false")])
    check("S06b", "db_unchanged", after["ent"] == [] and after["ah"] == base["ah"])
    check("S06b", "one_commit_dropped_never_replayed", stmts(r.log, "COMMIT") == 1 and stmts(r.log, "INSERT INTO AH_CANCEL_RETURN") == 1)
    sentinel_ok("S06b", base, after, r.log)
    evidence["S06"] = {"facts": r.facts, "log": r.log}

    # S07 lost acknowledgement after durable commit
    reset()
    PX.arm("lost_ack")
    r = Run("S07", "cancel", [102]).finish()
    after = snap()
    expect(r, [("cancel.outcome", "Committed"), ("cancel.reconciled", "true"), ("cancel.unresolved", "false")])
    check("S07", "durable_both_changes", len(after["ent"]) == 1 and listing(after, 102) is None, after["ent"])
    check("S07", "ack_suppressed_one_commit_one_write_pair", any("suppressed" in ln for ln in r.log) and stmts(r.log, "COMMIT") == 1
          and stmts(r.log, "INSERT INTO AH_CANCEL_RETURN") == 1 and stmts(r.log, "DELETE FROM AUCTION_HOUSE") == 1)
    sentinel_ok("S07", base, after, r.log)
    evidence["S07"] = {"after": after, "facts": r.facts, "log": r.log}

    # S08 orphaned in-flight session + repository recreation (two release variants)
    for variant in ("commit", "rollback"):
        sc = "S08-" + variant
        reset()
        PX.arm("orphan_commit")
        r = Run(sc, "orphan", [100])
        check(sc, "orphaned_sync", r.next_sync() == "ORPHANED")
        mid = snap()
        check(sc, "server_txn_pending_nothing_visible", mid["ent"] == [] and listing(mid, 100) is not None)
        expect(r, [("a_cancel.outcome", "Unknown"), ("a_cancel.reason", "ReconcileBlocked"), ("a_cancel.unresolved", "true")])
        r.go()
        check(sc, "released_sync", r.next_sync() == "RELEASED")
        expect(r, [("b_reconcile.outcome", "Unknown"), ("b_reconcile.reason", "ReconcileBlocked"), ("b_reconcile.unresolved", "true"),
                   ("b_cancel.reason", "PriorOutcomeUnresolved")])
        PX.release_orphan(variant == "commit")
        time.sleep(1.5)
        r.go()
        r.finish()
        after = snap()
        if variant == "commit":
            expect(r, [("b_reconcile2.outcome", "Committed"), ("b_reconcile2.unresolved", "false"), ("b_cancel2.outcome", "AlreadyCancelled")])
            check(sc, "durable_after_release", len(after["ent"]) == 1 and listing(after, 100) is None)
        else:
            expect(r, [("b_reconcile2.outcome", "NoChange"), ("b_reconcile2.reason", "NotCommitted"), ("b_cancel2.outcome", "Committed")])
            check(sc, "single_entitlement_after_explicit_new_attempt", len(after["ent"]) == 1 and listing(after, 100) is None)
        check(sc, "orphan_commit_never_replayed_by_repository", stmts(r.log, "INSERT INTO AH_CANCEL_RETURN") == (1 if variant == "commit" else 2))
        sentinel_ok(sc, base, after, r.log)
        evidence[sc] = {"mid": mid, "after": after, "facts": r.facts, "log": r.log}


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
    check("S09", "instance_dir_removed", cleanup.get("instance_dir_removed"))
    check("S09", "ports_closed", cleanup.get("port_%d_closed" % DB_PORT) and cleanup.get("port_%d_closed" % PROXY_PORT), cleanup)
    summary = {"passed": sum(x["pass"] for x in results), "failed": sum(not x["pass"] for x in results), "total": len(results)}
    json.dump({"summary": summary, "results": results, "cleanup": cleanup, "evidence": evidence, "proxy_full_log": PX.log if PX else []},
              open(os.path.join(OUT, "live-results.json"), "w"), indent=1, default=str)
    print("SUMMARY", summary)
sys.exit(1 if summary["failed"] else 0)
