"""AH-BUY-1 live runtime qualification runner (disposable MariaDB; optional real DSSearch for the expiry race).

DEFAULT = PLAN ONLY. Starts a private throwaway MariaDB (own datadir, loopback ports, generated credentials, synthetic
data), a fault-injection proxy on the ledger connections only, an independent observer, and (when given) the real
DSSearch build running the AH-EXP-1 expiry task against the same instance. The model inventory adapter uses a direct
connection to a synthetic MyISAM char_inventory (slot 0 = gil), so gil and item conservation are checked across every
successful, rejected and interrupted purchase.

  py -3 ah_purchase_live.py <client exe> <out_dir> [--execute-authorized] [--search-exe <DSSearch exe>]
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
DB_PORT, PROXY_PORT = 33961, 33962
LOCK_WAIT_S = 20
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
INST = os.path.join(REPO, "tmp", "ah-buy-live")

SCENARIOS = [
    "PB00 admission: healthy admits; MyISAM purchase table, MyISAM delivery_box, missing trigger and missing table are refused before any write",
    "PB01 exact bid: sale at the bid, obligation granted, seller credited the bid, buyer debited the bid, item added, conservation",
    "PB02 overbid: sold at the BID (not the asking price); asking price kept separately; seller credited and buyer debited the bid",
    "PB03 underbid and zero bid: nothing changes",
    "PB04 lowest price chosen among eligible listings",
    "PB05 equal-price ties: oldest listing first, then lowest id",
    "PB06 insufficient gil: refused before any commit",
    "PB07 full inventory: refused before commit; bag filled after precheck -> sale recorded, grant NotGranted, owed, completed once later",
    "PB08 concurrent buyers: one listing -> exactly one sale; two listings -> one each",
    "PB09 concurrent purchase vs cancel on one listing (repeated): exactly one wins, item accounted once",
    "PB10 concurrent purchase vs the real expiry task (row held, repeated): exactly one of sold or expired, item accounted once",
    "PB11 duplicate requests: repeated delivery grants once; repeated identical buy with one listing sells once",
    "PB12 interrupted: death after the sale, before the debit, after the debit, after the item; restart recovery; never repeated; failed add",
    "PB13 unknown commit outcomes: lost acknowledgement reconciles to Committed; dropped COMMIT reconciles to NotCommitted; lost state-3 acknowledgement",
    "PB14 ledger connection never names the MyISAM inventory table; cleanup receipt",
]

if "--execute-authorized" not in sys.argv:
    print("PLAN ONLY (nothing started). Scenarios:")
    for s in SCENARIOS:
        print(" -", s)
    print("Instance: %s on 127.0.0.1:%d (proxy %d), innodb_lock_wait_timeout=%ds, deleted at the end." % (INST, DB_PORT, PROXY_PORT, LOCK_WAIT_S))
    sys.exit(0)

import mysql.connector  # noqa: E402

EXE, OUT = sys.argv[1], sys.argv[2]
SEARCH_EXE = sys.argv[sys.argv.index("--search-exe") + 1] if "--search-exe" in sys.argv else None
os.makedirs(OUT, exist_ok=True)
PW = "q" + __import__("hashlib").sha256(os.urandom(32)).hexdigest()[:20]  # never written to evidence
DB, BAD_MYISAM, BAD_DBOX, BAD_NOTRIG, BAD_NOTBL = "ahb_synth", "ahb_bad_myisam", "ahb_bad_dbox", "ahb_bad_notrig", "ahb_bad_notbl"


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
SEARCH = None
SQLDIR = os.path.join(REPO, "sql")


def sql_file(path, myisam=False):
    t = open(path, encoding="utf8", errors="replace").read()
    return t.replace("ENGINE=InnoDB", "ENGINE=MyISAM") if myisam else t


def mariadb(args, sql_text=None, db=None, force=False):
    cmd = [os.path.join(BIN, "mariadb.exe"), "-h127.0.0.1", "-P%d" % DB_PORT, "-uroot", "-p" + PW + "_root", "--max-allowed-packet=64M"]
    if force:
        cmd.append("--force")
    if db:
        cmd.append(db)
    return subprocess.run(cmd + list(args), input=sql_text, text=True, encoding="utf8", errors="replace", capture_output=True)


SYNTH = """CREATE TABLE `char_inventory` (charid int unsigned NOT NULL, location tinyint unsigned NOT NULL,
  slot tinyint unsigned NOT NULL, itemId smallint unsigned NOT NULL, quantity int unsigned NOT NULL,
  PRIMARY KEY (charid, location, slot)) ENGINE=MyISAM;
CREATE TABLE `item_basic` (itemid smallint unsigned NOT NULL, stacksize int unsigned NOT NULL DEFAULT 1, PRIMARY KEY (itemid)) ENGINE=MyISAM;
INSERT INTO item_basic VALUES (4096,1),(4097,12),(5000,1);
CREATE TABLE `chars` (charid int unsigned NOT NULL, charname varchar(15) NOT NULL, PRIMARY KEY (charid)) ENGINE=MyISAM;
INSERT INTO chars VALUES (101,'Buyerone'),(102,'Buyertwo'),(103,'Buyerthree'),(201,'Vendorone'),(202,'Vendortwo');
"""


def make_db(name, myisam_purchase=False, myisam_dbox=False, triggers=True, purchase_table=True):
    r = mariadb([], "CREATE DATABASE %s;" % name)
    assert r.returncode == 0, r.stderr
    parts = [sql_file(os.path.join(SQLDIR, "auction_house.sql")), sql_file(os.path.join(SQLDIR, "delivery_box.sql"), myisam_dbox)]
    r = mariadb([], "\n".join(parts), db=name)
    assert r.returncode == 0, r.stderr
    if triggers:
        mariadb([], sql_file(os.path.join(SQLDIR, "triggers.sql")), db=name, force=True)  # unrelated triggers fail on missing tables: ignored
    if purchase_table:
        r = mariadb([], sql_file(os.path.join(SQLDIR, "slices", "ah-buy-1", "ah_purchase_return.sql"), myisam_purchase), db=name)
        assert r.returncode == 0, r.stderr
    r = mariadb([], sql_file(os.path.join(SQLDIR, "slices", "ah-cancel-consumer", "ah_cancel_return_v2.sql")), db=name)
    assert r.returncode == 0, r.stderr
    r = mariadb([], SYNTH, db=name)
    assert r.returncode == 0, r.stderr
    r = mariadb([], "GRANT SELECT,INSERT,UPDATE,DELETE,TRIGGER ON %s.* TO 'ahq'@'127.0.0.1'; GRANT SELECT ON %s.* TO 'ahq_obs'@'127.0.0.1';" % (name, name))
    assert r.returncode == 0, r.stderr


def start_instance():
    global SERVER
    assert not os.path.exists(INST), "instance dir already exists: refuse to reuse"
    os.makedirs(INST)
    data = os.path.join(INST, "data")
    subprocess.run([os.path.join(BIN, "mariadb-install-db.exe"), "--datadir=" + data, "--port=%d" % DB_PORT,
                    "--password=" + PW + "_root"], check=True, stdout=subprocess.DEVNULL)
    SERVER = subprocess.Popen([os.path.join(BIN, "mariadbd.exe"), "--no-defaults", "--datadir=" + data, "--port=%d" % DB_PORT,
                               "--bind-address=127.0.0.1", "--skip-name-resolve", "--default-storage-engine=InnoDB",
                               "--innodb-lock-wait-timeout=%d" % LOCK_WAIT_S, "--console"],
                              stdout=open(os.path.join(INST, "server.log"), "w"), stderr=subprocess.STDOUT)
    for _ in range(60):
        try:
            socket.create_connection(("127.0.0.1", DB_PORT), 1).close()
            break
        except OSError:
            time.sleep(1)
    else:
        raise RuntimeError("instance did not start")
    time.sleep(2)
    r = mariadb([], "CREATE USER 'ahq'@'127.0.0.1' IDENTIFIED VIA mysql_native_password USING PASSWORD('%s'); "
                    "CREATE USER 'ahq_obs'@'127.0.0.1' IDENTIFIED VIA mysql_native_password USING PASSWORD('%s');" % (PW, PW))
    assert r.returncode == 0, r.stderr
    make_db(DB)
    make_db(BAD_MYISAM, myisam_purchase=True)
    make_db(BAD_DBOX, myisam_dbox=True)
    make_db(BAD_NOTRIG, triggers=False)
    make_db(BAD_NOTBL, purchase_table=False)


def start_search():
    global SEARCH
    d = os.path.join(INST, "search")
    os.makedirs(os.path.join(d, "conf"))
    os.makedirs(os.path.join(d, "log"))
    conf = ("mysql_host: 127.0.0.1\nmysql_port: %d\nmysql_login: ahq\nmysql_password: %s\nmysql_database: %s\n"
            "expire_auctions: 1\nexpire_days: 30\nexpire_interval: 5\n" % (DB_PORT, PW, DB))
    open(os.path.join(d, "conf", "search_server.conf"), "w").write(conf)
    shutil.copy(SEARCH_EXE, os.path.join(d, "DSSearch.exe"))
    for dll in ("libmariadb64.dll", "lua51_64.dll", "libzmq_64.dll", "libzmq-d_64.dll"):
        if os.path.exists(os.path.join(REPO, dll)):
            shutil.copy(os.path.join(REPO, dll), d)
    SEARCH = subprocess.Popen([os.path.join(d, "DSSearch.exe")], cwd=d, stdout=open(os.path.join(INST, "search.log"), "w"), stderr=subprocess.STDOUT)
    time.sleep(3)


def stop_and_clean():
    receipt = {}
    for nm in ("server.log", "search.log"):
        try:
            shutil.copy(os.path.join(INST, nm), os.path.join(OUT, nm))
        except OSError:
            pass
    for proc, label in ((SEARCH, "search_pid"), (SERVER, "server_pid")):
        if proc:
            receipt[label] = proc.pid
            proc.terminate()
            try:
                proc.wait(30)
            except Exception:
                proc.kill()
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


BUYERS = {101: 10000, 102: 10000, 103: 50}
S_TOTAL = sum(BUYERS.values())
CTX = {"items": {}}   # item id -> number of listings created since reset (N)


def reset(db=DB):
    w = conn("ahq", db)
    c = w.cursor()
    for t in ("auction_house", "delivery_box", "ah_purchase_return", "ah_purchase_abort", "ah_cancel_return", "char_inventory"):
        try:
            c.execute("DELETE FROM %s" % t)
        except mysql.connector.errors.ProgrammingError:
            pass  # the deliberately broken schemas lack a table
    for b, g in BUYERS.items():
        c.execute("INSERT INTO char_inventory VALUES (%s,0,0,65535,%s)", (b, g))
    c.close()
    w.close()
    CTX["items"] = {}


def add_listing(lid, vendor, item, stack, price, date=None, age=0, db=DB):
    w = conn("ahq", db)
    c = w.cursor()
    if date is None:
        c.execute("INSERT INTO auction_house (id,itemid,stack,seller,seller_name,date,price) VALUES (%s,%s,%s,%s,'vendor',UNIX_TIMESTAMP()-%s,%s)", (lid, item, stack, vendor, age, price))
    else:
        c.execute("INSERT INTO auction_house (id,itemid,stack,seller,seller_name,date,price) VALUES (%s,%s,%s,%s,'vendor',%s,%s)", (lid, item, stack, vendor, date, price))
    c.close()
    w.close()
    CTX["items"][item] = CTX["items"].get(item, 0) + 1


def fill_bag(buyer, count=80):
    w = conn("ahq")
    c = w.cursor()
    for s in range(1, count + 1):
        c.execute("INSERT INTO char_inventory VALUES (%s,0,%s,5000,1)", (buyer, s))
    c.close()
    w.close()


def obs(sql, args=(), db=DB):
    o = conn("ahq_obs", db)
    c = o.cursor()
    c.execute(sql, args)
    rows = c.fetchall()
    c.close()
    o.close()
    return rows


def ah(lid):
    r = obs("SELECT IFNULL(buyer_name,''), sale, price FROM auction_house WHERE id=%s", (lid,))
    return r[0] if r else None


def ob(lid):
    r = obs("SELECT state, seller, price, asking, vendor FROM ah_purchase_return WHERE listing_id=%s", (lid,))
    return r[0] if r else None


def canc(lid):
    r = obs("SELECT state FROM ah_cancel_return WHERE listing_id=%s", (lid,))
    return r[0][0] if r else None


def gil(b):
    r = obs("SELECT quantity FROM char_inventory WHERE charid=%s AND location=0 AND slot=0", (b,))
    return int(r[0][0]) if r else None


def inv(b, item):
    return int(obs("SELECT COUNT(*) FROM char_inventory WHERE charid=%s AND location=0 AND slot>0 AND itemId=%s", (b, item))[0][0])


def proceeds(v):
    return int(obs("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE charid=%s AND box=1 AND itemid=65535", (v,))[0][0])


def box_items(v, item):
    return int(obs("SELECT COUNT(*) FROM delivery_box WHERE charid=%s AND box=1 AND itemid=%s", (v, item))[0][0])


def states():
    return {int(r[0]): int(r[1]) for r in obs("SELECT state, COUNT(*) FROM ah_purchase_return GROUP BY state")}


results, evidence = [], {}


def check(sc, name, ok, detail=""):
    results.append({"scenario": sc, "check": name, "pass": bool(ok), "detail": str(detail)[:300]})
    print("%s %s/%s %s" % ("PASS" if ok else "FAIL", sc, name, str(detail)[:160]), flush=True)


def conserve(sc, item=4096, ambiguous_ok=False):
    """Gil: buyers + seller proceeds + in transit (debited, seller not yet paid) == initial total. Rows in states 2/4 may or may
    not have debited, so both are accepted and reported. Items: listed (reserved included, delivered excluded) + buyer
    inventory (+ delivery-box returns) == created."""
    transit = int(obs("SELECT IFNULL(SUM(r.price),0) FROM ah_purchase_return r JOIN auction_house a ON a.id=r.listing_id "
                      "WHERE r.state=3 AND a.sale=0")[0][0])
    amb = obs("SELECT IFNULL(SUM(price),0), COUNT(*) FROM ah_purchase_return WHERE state IN (2,4)")[0]
    buyers = sum(gil(b) or 0 for b in BUYERS)
    vend = sum(proceeds(v) for v in (201, 202))
    total = buyers + vend + transit                          # every ambiguous row assumed NOT debited
    if int(amb[1]) == 0:
        ok_gil = S_TOTAL == total
    else:
        ok_gil = ambiguous_ok and S_TOTAL in (total, total + int(amb[0]))
    check(sc, "gil_conserved", ok_gil, "S=%d buyers=%d proceeds=%d transit=%d amb=%s" % (S_TOTAL, buyers, vend, transit, amb))
    n = CTX["items"].get(item, 0)
    listed = int(obs("SELECT COUNT(*) FROM auction_house a LEFT JOIN ah_purchase_return r ON r.listing_id=a.id "
                     "WHERE a.itemid=%s AND a.sale=0 AND IFNULL(r.state,0)<>3", (item,))[0][0])
    held = sum(inv(b, item) for b in BUYERS)
    amb_items = int(obs("SELECT COUNT(*) FROM ah_purchase_return WHERE state IN (2,4) AND itemid=%s", (item,))[0][0])
    returned = sum(box_items(v, item) for v in (201, 202)) + int(obs("SELECT COUNT(*) FROM ah_cancel_return WHERE itemid=%s", (item,))[0][0])
    seen = listed + held + returned
    ok_items = (seen == n) if amb_items == 0 else ((seen == n or seen - amb_items == n) and ambiguous_ok)
    check(sc, "items_conserved", ok_items, "created=%d listed=%d held=%d returned=%d amb=%d" % (n, listed, held, returned, amb_items))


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


def opts(**kw):
    return ["%s=%s" % (k, v) for k, v in kw.items()]


def buy(sc, buyer, bid, item=4096, stack=0, tag="r", name=None, db=DB, **extra):
    names = {101: "Buyerone", 102: "Buyertwo", 103: "Buyerthree"}
    return Run(sc, "buy", opts(buyer=buyer, name=name or names[buyer], bid=bid, item=item, stack=stack, tag=tag, **extra), db=db).finish()


def expect(r, pairs):
    for k, want in pairs:
        got = r.f(k)
        check(r.sc, "fact:" + k, got == want, "got=%s want=%s" % (got, want))


def campaign():
    # PB00 admission
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    r = Run("PB00", "admit").finish()
    expect(r, [("admit.ok", "true"), ("consumer.admit.ok", "true")])
    for sc, db in (("PB00-myisam-purchase-table", BAD_MYISAM), ("PB00-myisam-delivery-box", BAD_DBOX), ("PB00-missing-trigger", BAD_NOTRIG), ("PB00-missing-table", BAD_NOTBL)):
        reset(db)
        add_listing(100, 201, 4096, 0, 1000, db=db)
        r = Run(sc, "admit", db=db).finish()
        expect(r, [("admit.ok", "false")])
        r = buy(sc, 101, 1000, db=db)
        w = obs("SELECT IFNULL(buyer_name,''), sale FROM auction_house WHERE id=100", db=db)[0]
        refused = r.f("r.buy") == "NoChange" and w == ("", 0)
        if sc != "PB00-missing-table":
            refused = refused and obs("SELECT COUNT(*) FROM ah_purchase_return", db=db)[0][0] == 0
        check(sc, "buy_refused_nothing_mutated", refused, (r.f("r.buy"), w))
        check(sc, "no_proceeds_no_debit", obs("SELECT COUNT(*) FROM delivery_box", db=db)[0][0] == 0 and
              obs("SELECT quantity FROM char_inventory WHERE charid=101 AND slot=0", db=db)[0][0] == 10000)

    # PB01 exact bid
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    r = buy("PB01", 101, 1000)
    expect(r, [("r.buy", "Committed"), ("r.deliver0", "Granted"), ("r.state0", "3")])
    check("PB01", "sale_recorded_at_bid", ah(100) == ("Buyerone", 1000, 1000), ah(100))
    check("PB01", "obligation_granted_with_amounts", ob(100) == (3, 101, 1000, 1000, 201), ob(100))
    check("PB01", "buyer_debited_seller_credited_item_added", gil(101) == 9000 and proceeds(201) == 1000 and inv(101, 4096) == 1, (gil(101), proceeds(201), inv(101, 4096)))
    conserve("PB01")

    # PB02 overbid: sold at the bid, asking kept
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    r = buy("PB02", 101, 1500)
    expect(r, [("r.buy", "Committed"), ("r.asking", "1000"), ("r.deliver0", "Granted")])
    check("PB02", "sold_at_bid_not_asking", ah(100) == ("Buyerone", 1500, 1000), ah(100))
    check("PB02", "obligation_bid_and_asking_separate", ob(100) == (3, 101, 1500, 1000, 201), ob(100))
    check("PB02", "debit_and_credit_use_the_bid", gil(101) == 8500 and proceeds(201) == 1500, (gil(101), proceeds(201)))
    conserve("PB02")

    # PB03 underbid / zero bid
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    r = buy("PB03", 101, 999)
    expect(r, [("r.buy", "NoListing")])
    r0 = buy("PB03z", 101, 0)
    expect(r0, [("r.precheck", "NoGilOrAuthority")])
    check("PB03", "nothing_changed", ah(100) == ("", 0, 1000) and ob(100) is None and gil(101) == 10000 and proceeds(201) == 0)
    conserve("PB03")

    # PB04 lowest eligible price
    reset()
    add_listing(100, 201, 4096, 0, 1200)
    add_listing(101, 201, 4096, 0, 1000)
    add_listing(102, 202, 4096, 0, 1100)
    r = buy("PB04", 101, 1300)
    expect(r, [("r.buy", "Committed"), ("r.listing", "101"), ("r.asking", "1000")])
    check("PB04", "others_untouched_sold_at_bid", ah(101) == ("Buyerone", 1300, 1000) and ah(100) == ("", 0, 1200) and ah(102) == ("", 0, 1100), (ah(100), ah(101), ah(102)))
    check("PB04", "vendor_of_chosen_listing_credited_bid", proceeds(201) == 1300 and proceeds(202) == 0)
    conserve("PB04")

    # PB05 equal-price ties
    reset()
    add_listing(100, 201, 4096, 0, 1000, age=10)
    add_listing(101, 201, 4096, 0, 1000, age=20)      # older date, higher id
    r = buy("PB05a", 101, 1000)
    expect(r, [("r.listing", "101")])
    reset()
    add_listing(102, 201, 4096, 0, 1000, date=1700000000)
    add_listing(103, 202, 4096, 0, 1000, date=1700000000)   # same date: lowest id first
    r = buy("PB05b", 101, 1000)
    expect(r, [("r.listing", "102")])
    r = buy("PB05c", 102, 1000)
    expect(r, [("r.listing", "103")])
    conserve("PB05")

    # PB06 insufficient gil
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    r = buy("PB06", 103, 1000)
    expect(r, [("r.precheck", "NoGilOrAuthority")])
    check("PB06", "no_sale_no_obligation_no_proceeds", ah(100) == ("", 0, 1000) and ob(100) is None and proceeds(201) == 0 and gil(103) == 50)
    conserve("PB06")

    # PB07 full inventory
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    fill_bag(101)
    r = buy("PB07a", 101, 1000)
    expect(r, [("r.precheck", "NoFreeSlot")])
    check("PB07a", "refused_before_commit", ah(100) == ("", 0, 1000) and ob(100) is None and proceeds(201) == 0 and gil(101) == 10000)
    conserve("PB07a", item=4096)
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    r = buy("PB07b", 101, 1000, revalfull=1)                 # bag fills after the precheck
    expect(r, [("r.buy", "Committed"), ("r.deliver0", "NotGranted")])
    check("PB07b", "reserved_not_debited_seller_not_paid", ob(100)[0] == 0 and ah(100) == ("Buyerone", 0, 1000) and gil(101) == 10000 and proceeds(201) == 0 and inv(101, 4096) == 0, (ob(100), ah(100)))
    conserve("PB07b")
    r = Run("PB07c", "deliver", opts(id=100, buyer=101, item=4096, bid=1000)).finish()
    expect(r, [("r.code", "Granted")])
    check("PB07c", "completed_once_later", ob(100)[0] == 3 and gil(101) == 9000 and inv(101, 4096) == 1 and ah(100)[1] == 1000 and proceeds(201) == 1000)
    conserve("PB07c")

    # PB08 concurrent buyers
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    a = Run("PB08a", "buy_sync", opts(buyer=101, name="Buyerone", bid=1000, item=4096, tag="a"))
    b = Run("PB08b", "buy_sync", opts(buyer=102, name="Buyertwo", bid=1000, item=4096, tag="b"))
    check("PB08", "both_ready", a.next_sync() == "READY" and b.next_sync() == "READY")
    a.go(); b.go(); a.finish(); b.finish()
    codes = sorted([a.f("a.buy"), b.f("b.buy")])
    check("PB08", "exactly_one_sale", codes == ["Committed", "NoListing"], codes)
    check("PB08", "one_debit_one_item", gil(101) + gil(102) == 19000 and inv(101, 4096) + inv(102, 4096) == 1 and proceeds(201) == 1000)
    conserve("PB08a")
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    add_listing(101, 201, 4096, 0, 1100)
    a = Run("PB08c", "buy_sync", opts(buyer=101, name="Buyerone", bid=1100, item=4096, tag="a"))
    b = Run("PB08d", "buy_sync", opts(buyer=102, name="Buyertwo", bid=1100, item=4096, tag="b"))
    a.next_sync(); b.next_sync()
    a.go(); b.go(); a.finish(); b.finish()
    check("PB08", "two_listings_one_each", sorted([a.f("a.listing"), b.f("b.listing")]) == ["100", "101"] and a.f("a.buy") == "Committed" and b.f("b.buy") == "Committed", (a.f("a.listing"), b.f("b.listing")))
    check("PB08", "each_paid_the_bid", gil(101) == 8900 and gil(102) == 8900 and proceeds(201) == 2200, (gil(101), gil(102), proceeds(201)))
    conserve("PB08c")

    # PB09 purchase vs cancel
    wins = {"purchase": 0, "cancel": 0}
    for i in range(10):
        reset()
        add_listing(100, 201, 4096, 0, 1000)
        a = Run("PB09p", "buy_sync", opts(buyer=101, name="Buyerone", bid=1000, item=4096, tag="p"))
        c = Run("PB09c", "cancel_sync", opts(id=100, seller=201, item=4096, price=1000, tag="c"))
        a.next_sync(); c.next_sync()
        if i % 2 == 0:
            a.go(); c.go()
        else:
            c.go(); a.go()
        a.finish(); c.finish()
        sold = a.f("p.buy") == "Committed"
        cancelled = c.f("c.cancel") == "Committed"
        wins["purchase" if sold else "cancel"] += 1
        check("PB09", "iter%d_exactly_one_wins" % i, sold != cancelled, (a.f("p.buy"), c.f("c.cancel")))
        check("PB09", "iter%d_single_claim_rows" % i, (ob(100) is not None) == sold and (canc(100) is not None) == cancelled and not (ob(100) and canc(100) is not None), (ob(100), canc(100)))
        conserve("PB09-iter%d" % i)
    evidence["PB09"] = wins

    # PB10 purchase vs the real expiry task
    if SEARCH:
        outcomes = {"sold": 0, "expired": 0}
        for i in range(6):
            reset()
            lid = 100 + i
            add_listing(lid, 201, 4096, 0, 1000, age=40 * 86400)            # older than expire_days=30: the task wants it
            h = conn("ahq", autocommit=False)
            k = h.cursor()
            k.execute("SELECT id FROM auction_house WHERE id=%s FOR UPDATE", (lid,))
            k.fetchall()                                                    # hold the row: the expiry tick (<=5 s) blocks on it
            p = Run("PB10", "buy_sync", opts(buyer=101, name="Buyerone", bid=1000, item=4096, tag="p"))
            p.next_sync()
            if i < 3:
                time.sleep(7)                                               # expiry tick queues on the held row first
                p.go()
                time.sleep(1.5)                                             # then the purchase queues behind it
            else:
                p.go()
                time.sleep(1.5)                                             # the purchase queues first
                time.sleep(7)                                               # then the expiry tick queues behind it
            h.rollback(); h.close()                                         # release: both proceed
            p.finish()
            time.sleep(8)                                                   # let another tick run
            sold = p.f("p.buy") == "Committed"
            expired = ah(lid) is None
            outcomes["sold" if sold else "expired"] += 1
            check("PB10", "iter%d_exactly_one_of_sold_or_expired" % i, sold != expired, (p.f("p.buy"), ah(lid)))
            check("PB10", "iter%d_item_in_one_place" % i, (sold and box_items(201, 4096) == 0 and inv(101, 4096) == 1) or (expired and box_items(201, 4096) == 1 and inv(101, 4096) == 0),
                  (sold, box_items(201, 4096), inv(101, 4096)))
            conserve("PB10-iter%d" % i)
        evidence["PB10"] = outcomes
    else:
        check("PB10", "search_exe_supplied", False, "expiry race not run: --search-exe missing")

    # PB11 duplicates
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    r = buy("PB11a", 101, 1000, deliveries=2)
    expect(r, [("r.deliver0", "Granted"), ("r.deliver1", "AlreadyGranted")])
    check("PB11a", "debited_once_one_item", gil(101) == 9000 and inv(101, 4096) == 1)
    r = buy("PB11b", 101, 1000, tag="d")
    expect(r, [("d.buy", "NoListing")])
    check("PB11b", "second_identical_request_sold_nothing", gil(101) == 9000 and proceeds(201) == 1000)
    add_listing(101, 201, 4096, 0, 1000)
    r = buy("PB11c", 101, 1000, tag="e")
    expect(r, [("e.buy", "Committed"), ("e.listing", "101")])
    check("PB11c", "a_second_listing_is_a_second_sale", gil(101) == 8000 and inv(101, 4096) == 2 and proceeds(201) == 2000)
    conserve("PB11")

    # PB12 interrupted operations
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    r = buy("PB12a", 101, 1000, die="aftersale")
    check("PB12a", "died_after_reservation_obligation_durable", ob(100)[0] == 0 and proceeds(201) == 0 and ah(100)[1] == 0 and gil(101) == 10000 and inv(101, 4096) == 0, ob(100))
    conserve("PB12a")
    r = Run("PB12a2", "deliver", opts(id=100, buyer=101, item=4096, bid=1000)).finish()
    expect(r, [("r.code", "Granted")])
    check("PB12a2", "restart_recovery_completes_exactly_once", ob(100)[0] == 3 and gil(101) == 9000 and inv(101, 4096) == 1)
    r = Run("PB12a3", "deliver", opts(id=100, buyer=101, item=4096, bid=1000)).finish()
    expect(r, [("r.code", "AlreadyGranted")])
    check("PB12a3", "no_second_debit", gil(101) == 9000 and inv(101, 4096) == 1)
    conserve("PB12a3")
    for tag, die, want_gil, want_item in (("before", "before", 10000, 0), ("debit", "debit", 9000, 0), ("after", "after", 9000, 1)):
        reset()
        add_listing(100, 201, 4096, 0, 1000)
        sc = "PB12-" + tag
        buy(sc, 101, 1000, die=die)
        check(sc, "died_state2_seller_unpaid", ob(100)[0] == 2 and ah(100)[1] == 0 and proceeds(201) == 0, ob(100))
        r = Run(sc + "-rec", "recover", opts(id=100, buyer=101, item=4096, bid=1000, minage=0, then="deliver")).finish()
        expect(r, [("r.recover", "MarkedUncertain"), ("r.then.code", "Blocked")])
        check(sc, "quarantined_never_repeated", ob(100)[0] == 4 and gil(101) == want_gil and inv(101, 4096) == want_item, (ob(100), gil(101), inv(101, 4096)))
        conserve(sc, ambiguous_ok=True)
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    r = buy("PB12-failadd", 101, 1000, failadd=1)
    expect(r, [("r.deliver0", "Uncertain")])
    check("PB12-failadd", "uncertain_debit_done_item_absent_not_repeated", ob(100)[0] == 4 and gil(101) == 9000 and inv(101, 4096) == 0)
    r = Run("PB12-failadd2", "deliver", opts(id=100, buyer=101, item=4096, bid=1000)).finish()
    expect(r, [("r.code", "Blocked")])
    conserve("PB12-failadd", ambiguous_ok=True)

    # PB13 unknown commit outcomes
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    PX.arm("lost_ack")
    r = buy("PB13a", 101, 1000)
    expect(r, [("r.buy", "Unknown"), ("r.reconcile", "Committed"), ("r.deliver0", "Granted")])
    check("PB13a", "sold_once_after_lost_ack", ah(100) == ("Buyerone", 1000, 1000) and ob(100)[0] == 3 and gil(101) == 9000 and proceeds(201) == 1000 and inv(101, 4096) == 1)
    conserve("PB13a")
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    PX.arm("drop_before")
    r = buy("PB13b", 101, 1000)
    expect(r, [("r.buy", "Unknown"), ("r.reconcile", "NoChange")])
    check("PB13b", "not_committed_listing_unsold_nothing_changed", ah(100) == ("", 0, 1000) and ob(100) is None and proceeds(201) == 0 and gil(101) == 10000)
    r = buy("PB13b2", 101, 1000, tag="n")
    expect(r, [("n.buy", "Committed"), ("n.deliver0", "Granted")])
    conserve("PB13b2")
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    buy("PB13c", 101, 1000, die="aftersale")
    PX.arm("lost_ack", 2)                                   # claim and attempt commits pass; the state-3 record's acknowledgement is lost
    r = Run("PB13c2", "deliver", opts(id=100, buyer=101, item=4096, bid=1000)).finish()
    check("PB13c2", "reconciled_to_granted_by_fresh_read", r.f("r.code") in ("Granted",), r.f("r.code"))
    check("PB13c2", "single_debit_single_item_state3", ob(100)[0] == 3 and gil(101) == 9000 and inv(101, 4096) == 1)
    conserve("PB13c2")

    # PB15 one open obligation per buyer (AH-BUY-2): refused for owed (0) and quarantined (4) rows, other buyers unaffected
    for st in (0, 1, 2, 4):
        reset()
        add_listing(100, 201, 4096, 0, 1000)
        add_listing(101, 201, 4096, 0, 1000)
        buy("PB15a", 101, 1000, die="aftersale")
        w = conn("ahq")
        c = w.cursor()
        c.execute("UPDATE ah_purchase_return SET state=%s WHERE listing_id=100", (st,))
        c.close()
        w.close()
        r = buy("PB15-state%d" % st, 101, 1000)
        check("PB15-state%d" % st, "second_bid_refused_open_obligation", r.f("r.buy") == "NoChange" and r.f("r.reason") == "9" and ah(101) == ("", 0, 1000) and proceeds(201) == 0,
              (r.f("r.buy"), r.f("r.reason"), ah(101)))
        r = buy("PB15-other%d" % st, 102, 1000, tag="o")
        check("PB15-state%d" % st, "other_buyer_unaffected", r.f("o.buy") == "Committed" and ah(101)[0] == "Buyertwo", (r.f("o.buy"), ah(101)))

    # PB16 seller settlement: pending after delivery, paid exactly once even when two processes settle together
    for n in range(5):
        reset()
        add_listing(100, 201, 4096, 0, 1000)
        buy("PB16-%d" % n, 101, 1000, die="beforefinalize")
        check("PB16-%d" % n, "delivered_seller_pending", ob(100)[0] == 3 and ah(100) == ("Buyerone", 0, 1000) and proceeds(201) == 0 and gil(101) == 9000)
        conserve("PB16-%d" % n)
        a = Run("PB16a", "finalize_sync", opts(id=100, tag="a"))
        b = Run("PB16b", "finalize_sync", opts(id=100, tag="b"))
        a.next_sync(); b.next_sync(); a.go(); b.go(); a.finish(); b.finish()
        got = sorted([a.f("a.finalize"), b.f("b.finalize")])
        check("PB16-%d" % n, "paid_exactly_once", got == ["Done", "Nothing"] and proceeds(201) == 1000 and ah(100) == ("Buyerone", 1000, 1000), got)
        r = Run("PB16c", "finalize", opts(id=100)).finish()
        check("PB16-%d" % n, "repeat_pays_nothing", r.f("r.finalize") == "Nothing" and proceeds(201) == 1000)
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    buy("PB16u", 101, 1000, die="beforefinalize")
    PX.arm("lost_ack")
    r = Run("PB16u2", "finalize", opts(id=100)).finish()
    r2 = Run("PB16u3", "finalize", opts(id=100)).finish()
    check("PB16u", "unknown_commit_then_no_second_payment", r.f("r.finalize") == "Failed" and r2.f("r.finalize") == "Nothing" and proceeds(201) == 1000,
          (r.f("r.finalize"), r2.f("r.finalize"), proceeds(201)))

    # PB17 abort: only never-attempted reservations; raced against delivery
    for st in (0, 1, 2, 3, 4):
        reset()
        add_listing(100, 201, 4096, 0, 1000)
        buy("PB17a", 101, 1000, die="aftersale")
        w = conn("ahq"); c = w.cursor()
        c.execute("UPDATE ah_purchase_return SET state=%s WHERE listing_id=100", (st,))
        c.close(); w.close()
        r = Run("PB17-state%d" % st, "abort", opts(id=100)).finish()
        if st in (0, 1):
            ok = r.f("r.abort") == "Done" and ah(100) == ("", 0, 1000) and ob(100) is None and obs("SELECT COUNT(*) FROM ah_purchase_abort")[0][0] == 1
        else:
            ok = r.f("r.abort") == "Nothing" and ah(100) == ("Buyerone", 0, 1000) and ob(100)[0] == st
        check("PB17-state%d" % st, "abort_only_when_provably_unpaid", ok and proceeds(201) == 0 and gil(101) == 10000, (r.f("r.abort"), ah(100), ob(100)))
    r = buy("PB17b", 101, 1000, tag="z")
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    buy("PB17c", 101, 1000, die="aftersale")
    Run("PB17c1", "abort", opts(id=100)).finish()
    r = buy("PB17c2", 102, 1000, tag="o")
    check("PB17c", "restored_listing_sells_normally", r.f("o.buy") == "Committed" and ah(100) == ("Buyertwo", 1000, 1000) and proceeds(201) == 1000, ah(100))
    conserve("PB17c")
    wins = {"abort": 0, "deliver": 0}
    for n in range(10):
        reset()
        add_listing(100, 201, 4096, 0, 1000)
        buy("PB17r", 101, 1000, die="aftersale")
        a = Run("PB17ra", "abort_sync", opts(id=100, tag="a"))
        d = Run("PB17rd", "deliver_sync", opts(id=100, buyer=101, item=4096, bid=1000, tag="d"))
        a.next_sync(); d.next_sync()
        for x in ((a, d) if n % 2 == 0 else (d, a)):
            x.go()
        a.finish(); d.finish()
        aborted = a.f("a.abort") == "Done"
        delivered = d.f("d.code") == "Granted"
        wins["abort" if aborted else "deliver"] += 1
        check("PB17r", "iter%d_exactly_one" % n, aborted != delivered and inv(101, 4096) == (1 if delivered else 0) and gil(101) == (9000 if delivered else 10000),
              (a.f("a.abort"), d.f("d.code")))
        if delivered:
            Run("PB17rf", "finalize", opts(id=100)).finish()
        conserve("PB17r-%d" % n)
    evidence["PB17r"] = wins

    # PB18 database-enforced: one open purchase per buyer
    reset()
    w = conn("ahq"); c = w.cursor()
    ins = ("INSERT INTO ah_purchase_return (listing_id,seller,itemid,stack,price,asking,vendor,listed_at,state,created_at) "
           "VALUES (%s,101,4096,0,1,1,201,0,%s,0)")
    c.execute(ins, (500, 3)); c.execute(ins, (501, 3)); c.execute(ins, (502, 4))
    try:
        c.execute(ins, (503, 0)); dup = False
    except mysql.connector.errors.IntegrityError:
        dup = True
    c.close(); w.close()
    check("PB18", "second_open_row_rejected_granted_rows_unlimited", dup and obs("SELECT COUNT(*) FROM ah_purchase_return")[0][0] == 3)

    # PB19 recovery tool (tools/ah_recovery.py): the four unsettled cases, offline players, preview, authorization, duplicates
    conf = os.path.join(INST, "recovery.conf")
    open(conf, "w").write("mysql_host: 127.0.0.1\nmysql_port: %d\nmysql_login: root\nmysql_password: %s_root\nmysql_database: %s\n" % (DB_PORT, PW, DB))
    tool = os.path.join(REPO, "tools", "ah_recovery.py")

    def rec(*args):
        p = subprocess.run([sys.executable, tool, "--conf", conf] + list(args), capture_output=True, text=True)
        try:
            return p.returncode, json.loads(p.stdout)
        except ValueError:
            return p.returncode, {"error": p.stderr[-300:]}

    def auth(kind, lid, action, refund=False):
        extra = (["--refund"] if refund else []) + ["--authorize", "%s:%d:%s%s" % (kind, lid, action, ":refund" if refund else ""),
                                                   "--operator", "qa", "--reason", "qualification"]
        return rec("resolve", kind, str(lid), action, *extra)

    def age_rows():
        w = conn("ahq"); c = w.cursor()
        c.execute("UPDATE ah_purchase_return SET updated_at=IF(updated_at>400,updated_at-400,0), created_at=created_at-400")
        c.close(); w.close()

    def snap():
        return (obs("SELECT * FROM auction_house ORDER BY id"), obs("SELECT listing_id,state FROM ah_purchase_return ORDER BY 1"),
                obs("SELECT charid,slot,quantity FROM delivery_box ORDER BY 1,2"), obs("SELECT COUNT(*) FROM ah_recovery_audit")[0][0])

    mariadb([], sql_file(os.path.join(SQLDIR, "slices", "ah-rc", "ah_recovery_audit.sql")), db=DB)
    # (die point, state, gil the buyer lost, item held) = the three crash points and the forced add failure
    for sc, extra, gone, held, action, refund in (("before-debit", {"die": "before"}, 0, 0, "cancel", False),
                                                  ("after-debit", {"die": "debit"}, 1000, 0, "cancel", True),
                                                  ("after-item", {"die": "after"}, 1000, 1, "completed", False),
                                                  ("failed-add", {"failadd": 1}, 1000, 0, "cancel", True)):
        reset()
        add_listing(100, 201, 4096, 0, 1000)
        buy("PB19-" + sc, 101, 1000, **extra)
        if "die" in extra:
            Run("PB19q", "recover", opts(id=100, buyer=101, item=4096, bid=1000, minage=0)).finish()
        tag = "PB19-" + sc
        check(tag, "quarantined", ob(100)[0] == 4 and gil(101) == 10000 - gone and inv(101, 4096) == held, (ob(100), gil(101)))
        code, out = auth("purchase", 100, action, refund)
        check(tag, "young_row_refused", code == 2 and ob(100)[0] == 4, out)
        age_rows()
        before = snap()
        code, out = rec("report")
        check(tag, "report_lists_it_read_only", code == 0 and [x["listing_id"] for x in out["purchase"]] == [100] and snap() == before, out)
        code, out = rec("resolve", "purchase", "100", action, *(["--refund"] if refund else []))
        check(tag, "preview_changes_nothing", code == 0 and out["applied"] is False and out["changes"] and snap() == before, out)
        code, out = rec("resolve", "purchase", "100", action, "--authorize", "purchase:100:wrong", "--operator", "qa", "--reason", "x")
        check(tag, "wrong_authorization_refused", code == 2 and snap() == before, out)
        code, out = auth("purchase", 100, action, refund)
        refunded = int(obs("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE charid=101 AND itemid=65535")[0][0])
        if action == "completed":
            ok = ob(100)[0] == 3 and ah(100) == ("Buyerone", 1000, 1000) and proceeds(201) == 1000 and refunded == 0
        else:
            ok = ob(100) is None and ah(100) == ("", 0, 1000) and proceeds(201) == 0 and refunded == (1000 if refund else 0)
        check(tag, "applied_once_with_audit", code == 0 and out["applied"] and ok and obs("SELECT COUNT(*) FROM ah_recovery_audit WHERE listing_id=100")[0][0] >= 1,
              (out, ah(100), ob(100), refunded))
        after = snap()
        code, out = auth("purchase", 100, action, refund)
        check(tag, "repeat_refused_no_double_pay_or_refund", code == 2 and snap() == after, out)
        check(tag, "value_conserved", gil(101) + gil(102) + gil(103) + proceeds(201) + refunded == S_TOTAL - (gone if (action == "cancel" and not refund) else 0))

    # settle a delivered purchase; an online player blocks resolution of an unfinished one; cancellation obligations
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    buy("PB19s", 101, 1000, die="beforefinalize")
    code, out = auth("purchase", 100, "settle")
    check("PB19s", "settle_pays_once", code == 0 and proceeds(201) == 1000 and auth("purchase", 100, "settle")[0] == 2 and proceeds(201) == 1000, out)
    reset()
    add_listing(100, 201, 4096, 0, 1000)
    buy("PB19o", 101, 1000, die="aftersale")
    age_rows()
    mariadb([], "CREATE TABLE IF NOT EXISTS accounts_sessions (charid int unsigned NOT NULL); INSERT INTO accounts_sessions VALUES (101);", db=DB)
    code, out = auth("purchase", 100, "cancel")
    check("PB19o", "online_player_blocks_unfinished", code == 2 and "online" in out.get("refused", ""), out)
    mariadb([], "DELETE FROM accounts_sessions;", db=DB)
    code, out = auth("purchase", 100, "cancel")
    check("PB19o", "offline_player_resolved", code == 0 and ah(100) == ("", 0, 1000), out)
    for action, want in (("delivered", 3), ("redeliver", 0)):
        reset()
        cols = [r[0] for r in obs("SELECT column_name FROM information_schema.columns WHERE table_schema=%s AND table_name='ah_cancel_return' "
                                  "AND (is_nullable='NO' AND column_default IS NULL OR column_name='state')", (DB,))]
        vals = {"listing_id": 300, "seller": 201, "itemid": 4096, "stack": 0, "price": 1000, "state": 4}
        r = mariadb([], "INSERT INTO ah_cancel_return (%s) VALUES (%s);" % (",".join(cols), ",".join(str(vals.get(k, 1)) for k in cols)), db=DB)
        assert r.returncode == 0, r.stderr
        code, out = auth("cancel", 300, action)
        state = obs("SELECT state FROM ah_cancel_return WHERE listing_id=300")[0][0]
        check("PB19c", action, code == 0 and state == want and auth("cancel", 300, action)[0] == 2, (out, state))
    reset()
    code, out = rec("drain")
    check("PB19d", "drain_clean", code == 0 and out["safe_to_disable"], out)
    add_listing(100, 201, 4096, 0, 1000)
    buy("PB19d", 101, 1000, die="aftersale")
    code, out = rec("drain")
    check("PB19d", "drain_blocks_while_open", code == 1 and not out["safe_to_disable"], out)
    code, out = rec("preflight")
    check("PB19p", "preflight_admits_healthy", code == 0, out)

    # PB14 the ledger connection never names the MyISAM inventory table
    touched = [ln for ln in PX.log if " q: " in ln and "char_inventory" in ln]
    check("PB14", "ledger_connections_never_name_char_inventory", not touched, touched[:1])


PX = None
try:
    start_instance()
    if SEARCH_EXE:
        start_search()
    PX = Proxy()
    campaign()
finally:
    if PX:
        try:
            PX.srv.close()
        except OSError:
            pass
    cleanup = stop_and_clean()
    check("PB14", "instance_dir_removed", cleanup.get("instance_dir_removed"))
    check("PB14", "ports_closed", cleanup.get("port_%d_closed" % DB_PORT) and cleanup.get("port_%d_closed" % PROXY_PORT), cleanup)
    summary = {"passed": sum(x["pass"] for x in results), "failed": sum(not x["pass"] for x in results), "total": len(results)}
    json.dump({"summary": summary, "results": results, "cleanup": cleanup, "evidence": evidence, "proxy_full_log": PX.log if PX else []},
              open(os.path.join(OUT, "live-results.json"), "w"), indent=1, default=str)
    print("SUMMARY", summary)
sys.exit(1 if summary["failed"] else 0)
