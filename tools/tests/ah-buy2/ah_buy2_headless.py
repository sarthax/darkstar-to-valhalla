"""AH-BUY-2: real DSConnect + DSSearch + DSGame + XIHeadless qualification of the purchase handler (disposable stack only).

Stack (database, DSConnect, DSSearch, patched bot copy) comes from stack.sh; this runner owns DSGame so it can restart and
kill it. Faults are injected with test-only triggers in the disposable database (SLEEP/SIGNAL); no server code is instrumented.
Every scenario accounts gil and items including outstanding obligations; state 2/4 rows are reported as UNSETTLED.

  py -3 ah_buy2_headless.py <out_dir> [group,group...]      (run from the repository root)
"""
import hashlib
import json
import os
import struct
import subprocess
import sys
import threading
import time

ROOT = os.getcwd()
H = os.path.join(ROOT, "tmp", "hl2")
RUN = os.path.join(H, "run")
OUT = os.path.abspath(sys.argv[1])
GROUPS = sys.argv[2].split(",") if len(sys.argv) > 2 else ["pre", "core", "conc", "session", "econ", "crash", "schema", "modes"]
os.makedirs(OUT, exist_ok=True)
XTOOLS = os.path.join(H, "xibot", "tools")
sys.path.insert(0, XTOOLS)
DBPW = open(os.path.join(H, ".pw")).read().strip()
DB_PORT, MAP_PORT = 33931, 56335
os.environ.update(XIBOT_MCP_DLL=os.path.join(H, "xibot", "out", "mcp", "XiHeadless.dll"), XI_PORT_AUTH="55331", XI_PORT_DATA="55330",
                  XI_PORT_VIEW="55101", XI_DSP_CREATE="1", XI_TELEMETRY_DIR=os.path.join(OUT, "telemetry"),
                  XIBOT_NAVMESH_DIR=os.path.join(OUT, "nonav"))
import mcp_client  # noqa: E402
import mysql.connector  # noqa: E402

mcp_client.OUT = OUT
from mcp_client import McpBot  # noqa: E402

results, notes, unsettled = [], {}, []


def check(sc, name, ok, detail=""):
    results.append({"scenario": sc, "check": name, "pass": bool(ok), "detail": str(detail)[:400]})
    print("%s %s/%s %s" % ("PASS" if ok else "FAIL", sc, name, str(detail)[:200]), flush=True)


def note(sc, text):
    notes.setdefault(sc, []).append(str(text)[:600])
    print("NOTE %s %s" % (sc, str(text)[:300]), flush=True)


# ------------------------------------------------------------------ database (independent observer / seeding)
def conn(autocommit=True):
    return mysql.connector.connect(host="127.0.0.1", port=DB_PORT, user="root", password=DBPW, database="dsph", autocommit=autocommit)


def q(sql, args=()):
    c = conn()
    k = c.cursor()
    k.execute(sql, args)
    rows = k.fetchall() if k.description else []
    k.close()
    c.close()
    return rows


def one(sql, args=()):
    r = q(sql, args)
    return r[0][0] if r else None


# ------------------------------------------------------------------ DSGame ownership
class Game:
    proc = None
    n = 0

    @classmethod
    def conf(cls, **kv):
        p = os.path.join(RUN, "conf", "map_darkstar.conf")
        lines = [ln for ln in open(p, encoding="utf8").read().splitlines() if ln.split(":")[0].strip() not in kv]
        lines += ["%s: %s" % (k, v) for k, v in kv.items()]
        open(p, "w", encoding="utf8").write("\n".join(lines) + "\n")

    @classmethod
    def start(cls):
        cls.n += 1
        cls.log = os.path.join(OUT, "map-%02d.log" % cls.n)
        cls.proc = subprocess.Popen([os.path.join(RUN, "DSGame-server_64.exe"), "--ip", "127.0.0.1", "--port", str(MAP_PORT)], cwd=RUN,
                                    stdin=subprocess.DEVNULL, stdout=open(cls.log, "w"), stderr=subprocess.STDOUT)
        for _ in range(150):
            if "to work" in open(cls.log, errors="replace").read():
                return
            if cls.proc.poll() is not None:
                raise RuntimeError("DSGame exited, see " + cls.log)
            time.sleep(1)
        raise RuntimeError("DSGame not ready")

    @classmethod
    def kill(cls):
        if cls.proc and cls.proc.poll() is None:
            pid = cls.proc.pid
            cls.proc.kill()                  # TerminateProcess on our own child: real process death
            cls.proc.wait(30)
            return pid


# ------------------------------------------------------------------ bots
ACCTS = {"A": ("xhl01", "xhl01pw", "127.0.0.31"), "B": ("xhl02", "xhl02pw", "127.0.0.32"),
         "S": ("xhl03", "xhl03pw", "127.0.0.33"), "F": ("xhl04", "xhl04pw", "127.0.0.34")}
ids, names, bots = {}, {}, {}


def login(tags, settle=30):
    def go(t):
        b = McpBot(*ACCTS[t], tag=t)
        b.start(settle=settle)
        bots[t] = b
    ts = [threading.Thread(target=go, args=(t,)) for t in tags]
    for t in ts:
        t.start()
    for t in ts:
        t.join()


def logout(tags):
    ts = [threading.Thread(target=bots.pop(t).close) for t in tags if t in bots]
    for t in ts:
        t.start()
    for t in ts:
        t.join()


def drop(tag):
    """Abrupt disconnect: terminate our own bot process without a logout."""
    b = bots.pop(tag)
    b.p.kill()
    b.p.wait(30)


def restart_server(tags=("A", "B", "S"), **conf):
    for t in list(bots):
        drop(t)
    Game.kill()
    q("DELETE FROM accounts_sessions")     # disposable DB: clear sessions of the killed server so the bots may log in again
    if conf:
        Game.conf(**conf)
    Game.start()
    time.sleep(5)
    login(tags)


def ah(bot, action, price=0, item=0, slot=0, qty=0):
    body = bytearray(56)
    body[0] = action
    struct.pack_into("<I", body, 4, price)
    if action == 0x0E:
        struct.pack_into("<H", body, 8, item)
    elif action == 0x0B:
        body[8] = slot
        struct.pack_into("<H", body, 10, item)
    else:
        body[1] = slot
    body[12] = qty
    bots[bot].tool("send_raw", id=0x04E, bodyHex=bytes(body).hex())


def buy(tag, item, bid, stack=False, wait=2.5):
    ah(tag, 0x0E, price=bid, item=item, qty=0 if stack else 1)
    time.sleep(wait)


def open_ah(tag, wait=4):
    time.sleep(5)                       # history cooldown
    ah(tag, 0x05)
    time.sleep(wait)


class Seen:
    """Client-visible observations since construction: 0x04C results (bot log) and system chat lines."""
    def __init__(self, tag):
        self.tag = tag
        self.path = bots[tag].errpath
        self.off = os.path.getsize(self.path)
        self.chat0 = str(bots[tag].tool("recent_chat", limit=40))

    def auc(self):
        with open(self.path, errors="replace") as f:
            f.seek(self.off)
            return [ln.split("[auc] ", 1)[1].strip() for ln in f if "[auc] " in ln]

    def chat(self):
        r = bots[self.tag].tool("recent_chat", limit=40)
        lines = r if isinstance(r, list) else r.get("lines", r.get("chat", [r]))
        return [str(x) for x in lines if str(x) not in self.chat0 and "Auction House" in str(x)]


def client_gil(tag):
    return bots[tag].tool("snapshot").get("gil")


def client_has(tag, item):
    r = bots[tag].tool("inventory")
    items = r if isinstance(r, list) else r.get("items", [])
    return sum(int(i.get("qty", 0)) for i in items if int(i.get("itemId", -1)) == item)


def db_gil(tag):
    return int(one("SELECT quantity FROM char_inventory WHERE charid=%s AND location=0 AND slot=0", (ids[tag],)) or 0)


def db_has(tag, item):
    return int(one("SELECT IFNULL(SUM(quantity),0) FROM char_inventory WHERE charid=%s AND location=0 AND itemId=%s", (ids[tag], item)))


def setgil(tag, amount):
    bots[tag].gm("!setgil %d" % amount, settle=2)
    assert db_gil(tag) == amount, ("setgil", tag, amount, db_gil(tag))


def box_gil(tag="S"):
    return int(one("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE charid=%s AND itemid=65535", (ids[tag],)))


def listing(lid):
    r = q("SELECT IFNULL(buyer_name,''), sale, price FROM auction_house WHERE id=%s", (lid,))
    return r[0] if r else None


def obl(lid):
    r = q("SELECT state, seller, price, asking FROM ah_purchase_return WHERE listing_id=%s", (lid,))
    return r[0] if r else None


def obls(tag):
    return q("SELECT listing_id, state, price FROM ah_purchase_return WHERE seller=%s AND state<>3 ORDER BY listing_id", (ids[tag],))


_next_lid = [20000]
_items = []
created = {}


def item():
    return _items.pop(0)


def seed(it, price, stack=0, age=0, lid=None, seller="S"):
    if lid is None:
        # never reuse an id that still has a ledger row (real ids come from AUTO_INCREMENT and are not reused)
        lid = max(int(one("SELECT IFNULL(MAX(i),0) FROM (SELECT MAX(id) i FROM auction_house UNION ALL SELECT MAX(listing_id) "
                          "FROM ah_purchase_return UNION ALL SELECT MAX(listing_id) FROM ah_cancel_return) x")), 40000) + 1
    q("INSERT INTO auction_house (id,itemid,stack,seller,seller_name,date,price) VALUES (%s,%s,%s,%s,%s,UNIX_TIMESTAMP()-%s,%s)",
      (lid, it, stack, ids[seller], names[seller], age, price))
    created[it] = created.get(it, 0) + (12 if stack else 1)
    return lid


# ------------------------------------------------------------------ accounting
def money():
    return {"chars": sum(db_gil(t) for t in ids), "box": int(one("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE itemid=65535")),
            "transit": int(one("SELECT IFNULL(SUM(r.price),0) FROM ah_purchase_return r JOIN auction_house a ON a.id=r.listing_id "
                               "WHERE r.state=3 AND a.sale=0")),
            "amb": int(one("SELECT IFNULL(SUM(price),0) FROM ah_purchase_return WHERE state IN (2,4)"))}


def unsold_qty(i):
    """Items still held by listings: unsold rows, reserved ones included, delivered-but-unpaid ones excluded."""
    return int(one("SELECT IFNULL(SUM(IF(a.stack=1,12,1)),0) FROM auction_house a LEFT JOIN ah_purchase_return r ON r.listing_id=a.id "
                   "WHERE a.itemid=%s AND a.sale=0 AND IFNULL(r.state,0)<>3", (i,)))


def settle(sc, m0, it=None, fees=0):
    m1 = money()
    d = {k: m1[k] - m0[k] for k in m0}
    total = d["chars"] + d["box"] + d["transit"] + fees
    if d["amb"]:
        unsettled.append({"scenario": sc, "ambiguous_gil": d["amb"], "gil_delta_if_not_debited": total, "gil_delta_if_debited": total + d["amb"]})
        check(sc, "gil_accounted_UNSETTLED", total == 0 or total + d["amb"] == 0, "delta=%s ambiguous=%s" % (d, d["amb"]))
    else:
        check(sc, "gil_accounted", total == 0, d)
    for i in ([it] if isinstance(it, int) else (it or [])):
        unsold = unsold_qty(i)
        held = int(one("SELECT IFNULL(SUM(quantity),0) FROM char_inventory WHERE itemId=%s", (i,)))
        boxed = int(one("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE itemid=%s", (i,)))
        amb = int(one("SELECT IFNULL(SUM(IF(stack=1,12,1)),0) FROM ah_purchase_return WHERE itemid=%s AND state IN (2,4)", (i,)))
        seen = unsold + held + boxed
        n = created.get(i, 0)
        check(sc, "item_%d_accounted%s" % (i, "_UNSETTLED" if amb else ""), seen == n or (amb and seen - amb == n),
              "created=%d listed=%d held=%d box=%d ambiguous=%d" % (n, unsold, held, boxed, amb))


# ------------------------------------------------------------------ fault injection (disposable DB only)
def inject(kind, sleep=0):
    body = ("DO SLEEP(%d); " % sleep if sleep else "") + "SIGNAL SQLSTATE '45000';"
    t = {"claim": ("ah_purchase_return", "UPDATE", "NEW.state=1"), "finalize": ("ah_purchase_return", "UPDATE", "NEW.state=3"),
         "sale": ("ah_purchase_return", "INSERT", "1=1"), "debit": ("char_inventory", "UPDATE", "NEW.slot=0"),
         "additem": ("char_inventory", "INSERT", "1=1"), "proceeds": ("auction_house", "UPDATE", "NEW.sale<>0")}[kind]
    q("CREATE TRIGGER ahb2_%s BEFORE %s ON %s FOR EACH ROW BEGIN IF %s THEN %s END IF; END" % (kind, t[1], t[0], t[2], body))


def clear(kind):
    q("DROP TRIGGER IF EXISTS ahb2_%s" % kind)


def wait_sleeping(timeout=25):
    end = time.time() + timeout
    while time.time() < end:
        if one("SELECT COUNT(*) FROM information_schema.processlist WHERE state='User sleep'"):
            return True
        time.sleep(0.2)
    return False


def wait_idle(timeout=60):
    end = time.time() + timeout
    while time.time() < end and one("SELECT COUNT(*) FROM information_schema.processlist WHERE state='User sleep'"):
        time.sleep(0.5)


def clear_obligations(sc):
    """Test-operator cleanup between scenarios: record and then remove open rows so one scenario cannot block the next."""
    left = q("SELECT listing_id, seller, state, price, itemid FROM ah_purchase_return WHERE state<>3")
    if left:
        note(sc, "open obligations removed by the test operator after accounting: %s" % left)
        for r in left:
            q("DELETE FROM auction_house WHERE id=%s AND sale=0", (r[0],))
        q("DELETE FROM ah_purchase_return WHERE state<>3")
        for i in {int(r[4]) for r in left}:     # removed reservations leave the books with their items
            created[i] = unsold_qty(i) + int(one("SELECT IFNULL(SUM(quantity),0) FROM char_inventory WHERE itemId=%s", (i,))) + int(
                one("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE itemid=%s", (i,)))


# ------------------------------------------------------------------ preflight and setup
def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest()


def preflight():
    check("pre", "database_identity", os.path.normcase(os.path.normpath(one("SELECT @@datadir"))) == os.path.normcase(os.path.join(H, "data"))
          and one("SELECT @@port") == DB_PORT, (one("SELECT @@datadir"), one("SELECT @@port"), one("SELECT VERSION()")))
    eng = dict(q("SELECT table_name, engine FROM information_schema.tables WHERE table_schema='dsph' AND table_name IN "
                 "('auction_house','delivery_box','ah_purchase_return','ah_purchase_abort','ah_cancel_return','char_inventory','chars')"))
    notes["engines"] = eng
    check("pre", "ledger_tables_innodb", all(eng.get(t) == "InnoDB" for t in ("auction_house", "delivery_box", "ah_purchase_return", "ah_purchase_abort", "ah_cancel_return")), eng)
    trg = {r[0] for r in q("SELECT trigger_name FROM information_schema.triggers WHERE trigger_schema='dsph'")}
    check("pre", "required_triggers", {"auction_house_buy", "delivery_box_insert"} <= trg and not any(t.startswith("ahb2_") for t in trg), sorted(trg))
    notes["binaries"] = {n: sha(os.path.join(RUN, n)) for n in ("DSGame-server_64.exe", "DSConnect-server_64.exe", "DSSearch-server_64.exe")}
    notes["binaries"]["XiHeadless.dll"] = sha(os.environ["XIBOT_MCP_DLL"])
    notes["git_head"] = subprocess.run(["git", "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    notes["git_dirty"] = subprocess.run(["git", "status", "--short", "--untracked-files=no"], capture_output=True, text=True).stdout.split()
    cfg = [ln for n in ("map_darkstar.conf", "search_server.conf", "login_darkstar.conf") for ln in open(os.path.join(RUN, "conf", n), errors="replace")
           if ln.split(":")[0].strip() in ("mysql_host", "mysql_port", "mysql_database", "map_port", "ah_purchase_ledger", "ah_cancel_ledger",
                                           "ah_readonly_pages", "expire_auctions", "expire_days", "expire_interval", "login_auth_port")]
    notes["config"] = [c.strip() for c in cfg]
    check("pre", "config_points_only_at_disposable", all("127.0.0.1" in c for c in cfg if c.startswith("mysql_host")) and
          all(str(DB_PORT) in c for c in cfg if c.startswith("mysql_port")), notes["config"])
    ns = subprocess.run(["netstat", "-ano"], capture_output=True, text=True).stdout.splitlines()
    own = {ln.split()[1]: ln.split()[-1] for ln in ns if "LISTEN" in ln and ln.split()[1].rsplit(":", 1)[-1] in ("33931", "55331", "55102")}
    pids = open(os.path.join(H, "pids.txt")).read().split()
    check("pre", "ports_owned_by_our_processes", own and all(p in pids for p in own.values()), (own, pids))


def setup():
    if not q("SELECT 1 FROM chars LIMIT 1"):
        print("bootstrap: creating accounts and characters", flush=True)
        login(list(ACCTS))
        logout(list(ACCTS))
        time.sleep(100)
    for t, (a, _, _) in ACCTS.items():
        r = q("SELECT c.charid, c.charname FROM chars c JOIN accounts x ON x.id=c.accid WHERE x.login=%s", (a,))
        ids[t], names[t] = int(r[0][0]), r[0][1]
    for t in ("A", "B", "S"):     # logged out here: a roomy, empty bag (disposable characters only)
        q("UPDATE char_storage SET inventory=80 WHERE charid=%s", (ids[t],))
        q("DELETE FROM char_inventory WHERE charid=%s AND location=0 AND slot>0", (ids[t],))
        q("DELETE FROM delivery_box WHERE charid=%s", (ids[t],))
    q("DELETE FROM ah_purchase_return")
    q("DELETE FROM ah_purchase_abort")
    q("DELETE FROM auction_house")
    q("UPDATE chars SET gmlevel=1 WHERE charid IN (%s,%s,%s,%s)", tuple(ids.values()))
    used = {int(r[0]) for r in q("SELECT itemId FROM char_inventory")} | {int(r[0]) for r in q("SELECT itemid FROM auction_house")}
    for (i,) in q("SELECT itemid FROM item_basic WHERE stackSize=1 AND aH>0 AND (flags & 32768)=0 AND itemid BETWEEN 12300 AND 14000 ORDER BY itemid"):
        if int(i) not in used:
            _items.append(int(i))
    _next_lid[0] = int(one("SELECT GREATEST(IFNULL(MAX(id),0), 20000) FROM auction_house"))
    q("INSERT IGNORE INTO ah_purchase_return (listing_id,seller,vendor,itemid,stack,price,asking,listed_at,state,created_at,updated_at) "
      "SELECT 0,0,0,0,0,0,0,0,3,0,0 FROM DUAL WHERE 0")   # no-op: proves the table is writable by this schema
    notes["characters"] = {t: {"id": ids[t], "name": names[t]} for t in ids}
    size = int(one("SELECT inventory FROM char_storage WHERE charid=%s", (ids["F"],)))
    have = {int(r[0]) for r in q("SELECT slot FROM char_inventory WHERE charid=%s AND location=0", (ids["F"],))}
    for s in range(1, size + 1):
        if s not in have:
            q("INSERT INTO char_inventory (charid,location,slot,itemId,quantity) VALUES (%s,0,%s,4098,1)", (ids["F"], s))


# ------------------------------------------------------------------ scenarios
def core():
    for t in ("A", "B"):
        setgil(t, 100000)
    # H01 exact bid
    m, i = money(), item()
    lid, s = seed(i, 1000), Seen("A")
    buy("A", i, 1000)
    check("H01", "sale_and_obligation", listing(lid) == (names["A"], 1000, 1000) and obl(lid)[0] == 3, (listing(lid), obl(lid)))
    check("H01", "db_debit_item_proceeds", db_gil("A") == 99000 and db_has("A", i) == 1 and int(one("SELECT quantity FROM delivery_box WHERE itemsubid=%s AND itemid=65535", (i,))) == 1000)
    check("H01", "client_result_gil_inventory", s.auc() == ["result=bought item=%d" % i] and client_gil("A") == 99000 and client_has("A", i) == 1, (s.auc(), client_gil("A"), client_has("A", i)))
    settle("H01", m, i)
    # H02 overbid sells at the bid
    m, i = money(), item()
    lid, s = seed(i, 1000), Seen("A")
    buy("A", i, 1700)
    check("H02", "sold_at_bid_asking_kept", listing(lid) == (names["A"], 1700, 1000) and db_gil("A") == 97300 and obl(lid)[2:] == (1700, 1000), (listing(lid), db_gil("A")))
    check("H02", "client_sees_bid_debited", client_gil("A") == 97300 and len(s.auc()) == 1, (client_gil("A"), s.auc()))
    settle("H02", m, i)
    # H03 refusals and invalid input
    m, i = money(), item()
    lid = seed(i, 1000)
    for label, args in (("underbid", (i, 999)), ("zero_bid", (i, 0)), ("over_max_bid", (i, 3000000000)), ("gil_itemid", (65535, 1000)),
                        ("unknown_itemid", (65000, 1000)), ("stack_of_unstackable", (i, 1000, True))):
        s = Seen("A")
        buy("A", *args)
        check("H03", label + "_refused", listing(lid) == ("", 0, 1000) and db_gil("A") == 97300 and obl(lid) is None
              and not any("bought" in x for x in s.auc()), s.auc())
    setgil("B", 500)
    s = Seen("B")
    buy("B", i, 1000)
    check("H03", "insufficient_gil_refused", listing(lid) == ("", 0, 1000) and db_gil("B") == 500 and box_gil() >= 0 and s.auc() and "bought" not in s.auc()[0], s.auc())
    setgil("B", 100000)
    settle("H03", money(), i)
    # H04 lowest price, then oldest, then lowest id
    m, i = money(), item()
    hi = seed(i, 1200, age=900)
    newer = seed(i, 1000, age=10)
    older = seed(i, 1000, age=500)
    buy("A", i, 1300)
    check("H04", "lowest_price_then_oldest", listing(older)[1] == 1300 and listing(newer)[1] == 0 and listing(hi)[1] == 0, (listing(older), listing(newer), listing(hi)))
    buy("A", i, 1300)
    check("H04", "next_lowest", listing(newer)[1] == 1300 and listing(hi)[1] == 0)
    i2 = item()
    ts = int(time.time()) - 50
    a, b = seed(i2, 1000, lid=30002), seed(i2, 1000, lid=30001)
    q("UPDATE auction_house SET date=%s WHERE id IN (30001,30002)", (ts,))
    buy("A", i2, 1000)
    check("H04", "same_date_lowest_id", listing(30001)[1] == 1000 and listing(30002)[1] == 0, (listing(30001), listing(30002)))
    settle("H04", m, [i, i2])
    # H05 full stack
    m, i = money(), 4096
    before_q, before_c = db_has("A", i), client_has("A", i)
    created[i] = int(one("SELECT IFNULL(SUM(quantity),0) FROM char_inventory WHERE itemId=%s", (i,)))
    lid = seed(i, 600, stack=1)
    g = db_gil("A")
    s = Seen("A")
    buy("A", i, 650, stack=True)
    check("H05", "stack_of_12_once", db_has("A", i) == before_q + 12 and client_has("A", i) == before_c + 12 and db_gil("A") == g - 650 and listing(lid)[1] == 650,
          (db_has("A", i), client_has("A", i), s.auc()))
    settle("H05", m, i)
    # H06 full inventory, H07 rare already owned
    setgil("F", 50000) if "F" in bots else None
    m, i = money(), item()
    lid = seed(i, 1000)
    login(["F"])
    setgil("F", 50000)
    m = money()
    s = Seen("F")
    buy("F", i, 1000)
    check("H06", "full_bag_refused_nothing_mutated", listing(lid) == ("", 0, 1000) and db_gil("F") == 50000 and obl(lid) is None, s.auc())
    check("H06", "client_told_inventory_full", any("inventory-full" in x for x in s.auc()), s.auc())
    settle("H06", m, i)
    logout(["F"])
    rare = int(one("SELECT itemid FROM item_basic WHERE (flags & 32768)<>0 AND stackSize=1 AND aH>0 AND itemid BETWEEN 12300 AND 16000 "
                   "AND itemid NOT IN (SELECT itemId FROM char_inventory) LIMIT 1"))
    m = money()
    r1, r2 = seed(rare, 1000), seed(rare, 1000)
    buy("A", rare, 1000)
    s = Seen("A")
    buy("A", rare, 1000)
    check("H07", "rare_bought_once_then_refused", db_has("A", rare) == 1 and sorted([listing(r1)[1], listing(r2)[1]]) == [0, 1000], (db_has("A", rare), listing(r1), listing(r2)))
    check("H07", "client_told_rare_owned", any("inventory-full" in x for x in s.auc()), s.auc())
    settle("H07", m, rare)


def inv_row(tag, slot):
    r = q("SELECT itemId, quantity FROM char_inventory WHERE charid=%s AND location=0 AND slot=%s", (ids[tag], slot))
    return (int(r[0][0]), int(r[0][1])) if r else None


def listed_by(tag):
    return int(one("SELECT COUNT(*) FROM auction_house WHERE seller=%s AND sale=0", (ids[tag],)))


def put(tag, slot, itemid, qty, at):
    q("REPLACE INTO char_inventory (charid,location,slot,itemId,quantity) VALUES (%s,0,%s,%s,%s)", (ids[tag], at, itemid, qty))


def sell(slot, price=1000, stack=False, wait=2.5):
    ah("S", 0x0B, price=price, item=0, slot=slot, qty=0 if stack else 1)
    time.sleep(wait)


def sell_group():
    q("DELETE FROM auction_house WHERE seller=%s", (ids["S"],))
    logout(["S"])
    time.sleep(2)
    q("DELETE FROM char_inventory WHERE charid=%s AND location=0 AND slot>0", (ids["S"],))
    items = [item() for _ in range(10)]
    for n, i in enumerate(items):
        put("S", 0, i, 1, n + 1)
    put("S", 0, 4096, 12, 20)
    put("S", 0, 4096, 5, 21)
    time.sleep(30)
    login(["S"])
    setgil("S", 100000)
    snap = lambda: (listed_by("S"), db_gil("S"), q("SELECT slot,itemId,quantity FROM char_inventory WHERE charid=%s AND location=0 ORDER BY slot", (ids["S"],)))
    for name, args, kw in (("gil_slot", (0,), {}), ("gil_slot_stack", (0,), {"stack": True}), ("empty_slot", (40,), {}),
                           ("out_of_range_slot", (200,), {}), ("zero_price", (1,), {"price": 0}), ("over_max_price", (1,), {"price": 1000000000}),
                           ("stack_of_unstackable", (1,), {"stack": True}), ("partial_stack", (21,), {"stack": True})):
        before = snap()
        sell(*args, **kw)
        check("SELL", name + "_refused_nothing_changed", snap() == before, (before[:2], snap()[:2]))
    # failures around the two writes: nothing is duplicated, nothing is listed without the item leaving
    for name, trig in (("listing_insert_fails", "BEFORE INSERT ON auction_house FOR EACH ROW SIGNAL SQLSTATE '45000'"),
                       ("item_removal_fails", "BEFORE DELETE ON char_inventory FOR EACH ROW SIGNAL SQLSTATE '45000'")):
        before = snap()
        q("CREATE TRIGGER ahb2_sell " + trig)
        sell(1)
        clear("sell")
        check("SELL", name + "_leaves_item_and_no_listing", snap() == before, (before[:2], snap()[:2]))
    g = db_gil("S")
    sell(1)
    check("SELL", "single_listed_item_gone_fee_taken", listed_by("S") == 1 and inv_row("S", 1) is None and db_gil("S") < g, (listed_by("S"), g, db_gil("S")))
    sell(1)
    check("SELL", "same_request_again_lists_nothing", listed_by("S") == 1)
    sell(20, stack=True)
    check("SELL", "stack_listed_once", listed_by("S") == 2 and inv_row("S", 20) is None and one("SELECT stack FROM auction_house WHERE itemid=4096 AND seller=%s AND sale=0", (ids["S"],)) == 1)
    for s in range(2, 11):
        sell(s, wait=1.5)
    check("SELL", "limit_enforced_without_opening_sales_list", listed_by("S") == 7, listed_by("S"))
    bots["S"].tool("send_raw", id=0x7FE, bodyHex="")
    time.sleep(2)
    check("SELL", "replayed_datagram_lists_nothing", listed_by("S") == 7, listed_by("S"))
    q("DELETE FROM auction_house WHERE seller=%s", (ids["S"],))


def legacy_group():
    """Behaviour with no ledger: what the targeted safety package must still do and must refuse."""
    setgil("A", 100000)
    m, i = money(), item()
    lid = seed(i, 1000)
    s = Seen("A")
    buy("A", i, 1200)
    check("LEG", "buy_sells_at_bid", listing(lid)[1] == 1200 and db_has("A", i) == 1 and db_gil("A") == 98800, (listing(lid), s.auc()))
    settle("LEG", m, i)
    q("DELETE FROM auction_house WHERE seller=%s", (ids["S"],))
    m, i = money(), item()
    lid = seed(i, 1000)
    open_ah("S")
    ah("S", 0x0C, slot=0)
    time.sleep(4)
    check("LEG", "cancel_returns_item", listing(lid) is None and db_has("S", i) == 1, listing(lid))
    settle("LEG", m, i)
    i = item()
    lid = seed(i, 1000)
    q("UPDATE auction_house SET buyer_name='Ghost' WHERE id=%s", (lid,))      # the shape an old zero-price sale leaves
    open_ah("S")
    ah("S", 0x0C, slot=0)
    time.sleep(4)
    check("LEG", "cancel_refuses_listing_with_buyer", listing(lid) == ("Ghost", 0, 1000) and db_has("S", i) == 0, listing(lid))
    q("DELETE FROM auction_house WHERE id=%s", (lid,))
    q("DELETE FROM delivery_box WHERE charid=%s", (ids["S"],))
    i = item()
    lid = seed(i, 1000, age=40 * 86400)
    time.sleep(16)
    returned = int(one("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE charid=%s AND itemid=%s", (ids["S"], i)))
    check("LEG", "expiry_returns_once", listing(lid) is None and returned == 1, (listing(lid), returned))


DUMMY = 990001


def dummy_character():
    """A real chars row (so the shipped delete triggers run) copied from the seller."""
    c = conn()
    k = c.cursor()
    k.execute("CREATE TEMPORARY TABLE ahb2_dummy SELECT * FROM chars WHERE charid=%s", (ids["S"],))
    k.execute("UPDATE ahb2_dummy SET charid=%s, charname='Dummyseller'", (DUMMY,))
    k.execute("INSERT INTO chars SELECT * FROM ahb2_dummy")
    k.close()
    c.close()


def tool(*args):
    p = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "ah_recovery.py"), "--conf", os.path.join(RUN, "conf", "map_darkstar.conf")] + list(args),
                       capture_output=True, text=True)
    return p.returncode, p.stdout


def port_pid(port):
    for ln in subprocess.run(["netstat", "-ano"], capture_output=True, text=True).stdout.splitlines():
        f = ln.split()
        if len(f) > 4 and f[3] == "LISTENING" and f[1].rsplit(":", 1)[-1] == str(port):
            return int(f[4])


def kill_database():
    pid = port_pid(DB_PORT)
    assert str(pid) in open(os.path.join(H, "pids.txt")).read().split(), "not our database process"
    subprocess.run(["taskkill", "/PID", str(pid), "/F"], capture_output=True)
    return pid


def recover_database():
    """What an administrator does after the database dies: stop the servers, start the database, start the servers."""
    for t in list(bots):
        drop(t)
    Game.kill()
    for port in (55331, 55102):
        pid = port_pid(port)
        if pid and str(pid) in open(os.path.join(H, "pids.txt")).read().split():
            subprocess.run(["taskkill", "/PID", str(pid), "/F"], capture_output=True)
    flags = getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0)
    procs = [subprocess.Popen([r"C:\Program Files\MariaDB 12.3\bin\mariadbd.exe", "--no-defaults", "--datadir=" + os.path.join(H, "data"),
                               "--port=%d" % DB_PORT, "--bind-address=127.0.0.1", "--skip-name-resolve", "--default-storage-engine=InnoDB",
                               "--max-allowed-packet=256M", "--console"], stdout=open(os.path.join(H, "evidence", "mariadb.log"), "a"),
                              stderr=subprocess.STDOUT, creationflags=flags)]
    for _ in range(60):
        try:
            q("SELECT 1")
            break
        except mysql.connector.Error:
            time.sleep(1)
    notes.setdefault("table_check_after_db_death", []).append(str(q("CHECK TABLE char_inventory"))[:300])
    q("REPAIR TABLE char_inventory")
    for exe, log in (("DSConnect-server_64.exe", "connect.log"), ("DSSearch-server_64.exe", "search.log")):
        procs.append(subprocess.Popen([os.path.join(RUN, exe)], cwd=RUN, stdin=subprocess.DEVNULL,
                                      stdout=open(os.path.join(H, "evidence", log), "a"), stderr=subprocess.STDOUT, creationflags=flags))
    open(os.path.join(H, "pids.txt"), "w", newline="\n").write("\n".join(str(p.pid) for p in procs) + "\n")
    time.sleep(5)
    q("DELETE FROM accounts_sessions")
    Game.start()
    time.sleep(5)
    login(("A", "B", "S"))


def release():
    # R1 delivery box already crowded: the seller is still paid exactly once
    setgil("A", 5000)
    q("DELETE FROM delivery_box WHERE charid=%s", (ids["S"],))
    for s in range(8, 128):
        q("INSERT INTO delivery_box (charid,charname,box,slot,itemid,quantity,senderid,sender) VALUES (%s,%s,1,%s,4098,1,0,'filler')",
          (ids["S"], names["S"], s))
    m, i = money(), item()
    lid = seed(i, 1000)
    buy("A", i, 1000)
    paid = q("SELECT COUNT(*), IFNULL(SUM(quantity),0) FROM delivery_box WHERE charid=%s AND itemsubid=%s AND itemid=65535", (ids["S"], i))[0]
    check("R1", "crowded_delivery_box_paid_once", listing(lid)[1] == 1000 and (int(paid[0]), int(paid[1])) == (1, 1000), paid)
    note("R1", "seller delivery box held %s entries after the sale" % one("SELECT COUNT(*) FROM delivery_box WHERE charid=%s", (ids["S"],)))
    settle("R1", m, i)
    q("DELETE FROM delivery_box WHERE charid=%s AND sender='filler'", (ids["S"],))
    # R2 the seller character is deleted while a purchase is reserved
    setgil("A", 5000)
    dummy_character()
    names["D"], ids["D"] = "Dummyseller", DUMMY
    i = item()
    lid = seed(i, 1000, seller="D")
    inject("claim")
    buy("A", i, 1000)
    clear("claim")
    q("DELETE FROM chars WHERE charid=%s", (DUMMY,))
    del ids["D"], names["D"]
    check("R2", "delete_trigger_removed_listing", listing(lid) is None and obl(lid)[0] == 0)
    open_ah("A")
    check("R2", "buyer_not_charged_obligation_closed", obl(lid) is None and db_gil("A") == 5000 and db_has("A", i) == 0, (obl(lid), db_gil("A")))
    # R3 sale history never shows a reserved listing (the statement DSSearch issues)
    hist = ("SELECT sale, sell_date, seller_name, buyer_name FROM auction_house WHERE itemid = %s AND stack = 0 AND buyer_name IS NOT NULL "
            "AND sale != 0 ORDER BY sell_date DESC LIMIT 10")
    setgil("A", 5000)
    i = item()
    lid = seed(i, 1000)
    inject("additem")
    buy("A", i, 1000)
    clear("additem")
    check("R3", "reserved_listing_absent_from_history", q(hist, (i,)) == [] and reserved(lid, "A", 1000), q(hist, (i,)))
    # R4 recovery tool against the real server's database: read-only report, preflight, young row refused, then resolved
    code, out = tool("preflight")
    check("R4", "preflight_admits", code == 0, out)
    code, out = tool("report")
    check("R4", "report_lists_quarantined", code == 0 and str(lid) in out, out[:200])
    code, out = tool("drain")
    check("R4", "drain_blocks", code == 1, out)
    q("UPDATE ah_purchase_return SET updated_at=updated_at-400, created_at=created_at-400 WHERE listing_id=%s", (lid,))
    code, out = tool("resolve", "purchase", str(lid), "cancel", "--refund", "--authorize", "purchase:%d:cancel:refund" % lid, "--operator", "qa", "--reason", "qa")
    check("R4", "resolved_with_refund", code == 0 and listing(lid) == ("", 0, 1000) and obl(lid) is None and
          int(one("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE charid=%s AND itemid=65535", (ids["A"],))) == 1000, out[:300])
    q("DELETE FROM delivery_box WHERE charid=%s", (ids["A"],))
    q("DELETE FROM auction_house WHERE id=%s", (lid,))
    created[i] = 0
    # R5-R7 the database process dies while the purchase is in flight
    for sc, kind, state in (("R5-db-death-before-claim", "claim", 0), ("R6-db-death-during-debit", "debit", 2), ("R7-db-death-before-seller-pay", "proceeds", 3)):
        setgil("A", 5000)
        q("DELETE FROM delivery_box WHERE charid=%s", (ids["S"],))
        i = item()
        lid = seed(i, 1000)
        inject(kind, sleep=12)
        ah("A", 0x0E, price=1000, item=i, qty=1)
        reached = wait_sleeping()
        pid = kill_database()
        time.sleep(3)
        check(sc, "database_killed_in_flight", reached and pid, pid)
        recover_database()
        clear(kind)
        time.sleep(3)
        o, gil, have = obl(lid), db_gil("A"), db_has("A", i)
        paid = int(one("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE charid=%s AND itemsubid=%s AND itemid=65535", (ids["S"], i)))
        note(sc, "after restart: obligation=%s listing=%s gil=%d item=%d proceeds=%d" % (o, listing(lid), gil, have, paid))
        check(sc, "no_payout_without_debit", paid == 0 or (gil == 4000 and have == 1), (paid, gil, have))
        check(sc, "debit_and_item_at_most_once", gil in (4000, 5000) and have in (0, 1), (gil, have))
        if state == 2:
            check(sc, "ambiguous_stays_reserved", o is not None and o[0] in (2, 4) and reserved(lid, "A", 1000) and paid == 0, (o, listing(lid)))
        else:
            check(sc, "completes_exactly_once", o is not None and o[0] == 3 and listing(lid)[1] == 1000 and gil == 4000 and have == 1 and paid == 1000,
                  (o, listing(lid), gil, have, paid))
        clear_obligations(sc)


def pagination():
    """Paging on (standalone or enhanced binary): pages, 1.5 s refresh, exact-listing cancel on page 2, off again."""
    q("DELETE FROM auction_house WHERE seller=%s", (ids["S"],))
    restart_server(("A", "S"), ah_readonly_pages=1, ah_poc_writable=1)
    i = item()
    lids = [seed(i, 1000 + n) for n in range(10)]
    chat = lambda: str(bots["S"].tool("recent_chat", limit=8))
    open_ah("S")
    check("PAG", "page_one_of_two", "Page 1 of 2" in chat() and "of 10" in chat(), chat()[-200:])
    bots["S"].tool("say", message="!ahpage 2")
    time.sleep(1.8)
    ah("S", 0x05)
    time.sleep(3)
    check("PAG", "page_two_after_cooldown", "Page 2 of 2" in chat(), chat()[-200:])
    have = db_has("S", i)
    ah("S", 0x0C, slot=0)
    time.sleep(3)
    check("PAG", "unarmed_cancel_refused", listing(lids[7]) is not None and db_has("S", i) == have)
    ah("S", 0x0D, slot=0)
    time.sleep(1.5)
    ah("S", 0x0C, slot=0)
    time.sleep(4)
    check("PAG", "page_two_cancel_exact_listing", listing(lids[7]) is None and db_has("S", i) == have + 1 and
          all(listing(x) is not None for n, x in enumerate(lids) if n != 7), [n for n, x in enumerate(lids) if listing(x) is None])
    q("DELETE FROM auction_house WHERE seller=%s", (ids["S"],))
    restart_server(ah_readonly_pages=0, ah_poc_writable=0)
    open_ah("S")
    check("PAG", "disabled_shows_no_page_notice", "Page 1 of" not in str(bots["S"].tool("recent_chat", limit=1)))


def parallel(*fns):
    ts = [threading.Thread(target=f) for f in fns]
    for t in ts:
        t.start()
    for t in ts:
        t.join()


def conc():
    for t in ("A", "B"):
        setgil(t, 100000)
    # H08 simultaneous buyers
    for n in range(4):
        m, i = money(), item()
        lid = seed(i, 1000)
        sa, sb = Seen("A"), Seen("B")
        first, second = ("A", "B") if n % 2 == 0 else ("B", "A")
        parallel(lambda: ah(first, 0x0E, price=1000, item=i, qty=1), lambda: ah(second, 0x0E, price=1000, item=i, qty=1))
        time.sleep(3)
        check("H08", "iter%d_one_winner" % n, db_has("A", i) + db_has("B", i) == 1 and listing(lid)[1] == 1000 and
              sum("bought" in x for x in sa.auc() + sb.auc()) == 1, (sa.auc(), sb.auc()))
        settle("H08", m, i)
    # H09 purchase vs cancel
    wins = []
    for n in range(4):
        q("DELETE FROM auction_house WHERE seller=%s AND IFNULL(buyer_name,'')=''", (ids["S"],))
        for k in list(created):
            if k != 4096:
                pass
        m, i = money(), item()
        lid = seed(i, 1000)
        open_ah("S")
        fa = lambda: ah("A", 0x0E, price=1000, item=i, qty=1)
        fs = lambda: ah("S", 0x0C, slot=0)
        if n % 2 == 0:
            fa(); fs()
        else:
            fs(); fa()
        time.sleep(4)
        sold, cancelled = db_has("A", i) == 1, db_has("S", i) == 1
        wins.append("purchase" if sold else "cancel" if cancelled else "neither")
        check("H09", "iter%d_exactly_one" % n, sold != cancelled and (obl(lid) is not None) == sold, (sold, cancelled, listing(lid), obl(lid)))
        settle("H09", m, i)
    note("H09", "winners by send order (server serialises packets): %s" % wins)
    # H10 purchase vs expiry (real DSSearch)
    wins = []
    for n in range(4):
        m, i = money(), item()
        lid = seed(i, 1000, age=40 * 86400)
        h = conn(autocommit=False)
        k = h.cursor()
        k.execute("SELECT id FROM auction_house WHERE id=%s FOR UPDATE", (lid,))
        k.fetchall()
        if n < 2:
            time.sleep(7)
            ah("A", 0x0E, price=1000, item=i, qty=1)
            time.sleep(1.5)
        else:
            ah("A", 0x0E, price=1000, item=i, qty=1)
            time.sleep(7)
        h.rollback()
        h.close()
        time.sleep(9)
        sold, expired = db_has("A", i) == 1, listing(lid) is None
        wins.append("purchase" if sold else "expiry" if expired else "neither")
        check("H10", "iter%d_exactly_one" % n, sold != expired, (sold, expired, listing(lid), obl(lid)))
        settle("H10", m, i)
    note("H10", "winners: %s" % wins)
    # H11 duplicates, rapid repeats, successive purchases
    m, i = money(), item()
    l1, l2 = seed(i, 1000, age=20), seed(i, 1000, age=10)
    buy("A", i, 1000)
    g = db_gil("A")
    for _ in range(3):
        bots["A"].tool("send_raw", id=0x7FE, bodyHex="")     # byte-identical datagram (same packet sequence)
        time.sleep(1.5)
    check("H11", "replayed_datagram_buys_nothing", db_gil("A") == g and db_has("A", i) == 1 and listing(l2)[1] == 0, (db_gil("A"), listing(l2)))
    buy("A", i, 1000)
    check("H11", "same_content_new_packet_is_a_new_purchase", db_has("A", i) == 2 and db_gil("A") == g - 1000 and listing(l2)[1] == 1000)
    settle("H11", m, i)
    m, i = money(), item()
    ls = [seed(i, 1000, age=30 - k) for k in range(3)]
    for _ in range(5):
        ah("A", 0x0E, price=1000, item=i, qty=1)
    time.sleep(5)
    check("H11", "five_rapid_bids_three_listings_three_sales", db_has("A", i) == 3 and all(listing(x)[1] == 1000 for x in ls), (db_has("A", i), [listing(x) for x in ls]))
    settle("H11", m, i)


def session():
    setgil("A", 100000)
    m, i = money(), item()
    seed(i, 1000, age=20), seed(i, 1000, age=10)
    buy("A", i, 1000)
    logout(["A"])
    check("H12", "persisted_after_logout", db_has("A", i) == 1 and db_gil("A") == 99000)
    time.sleep(60)
    login(["A"])
    time.sleep(3)
    check("H12", "client_after_relog", client_has("A", i) == 1 and client_gil("A") == 99000, (client_has("A", i), client_gil("A")))
    ah("A", 0x0E, price=1000, item=i, qty=1)
    time.sleep(0.05)
    drop("A")                                      # abrupt disconnect right after the bid
    time.sleep(8)
    n = db_has("A", i)
    check("H12", "abrupt_disconnect_consistent", n in (1, 2) and db_gil("A") == 100000 - 1000 * n, (n, db_gil("A")))
    note("H12", "bid sent just before the client was killed: %s" % ("processed" if n == 2 else "never reached the server"))
    settle("H12", m, i)
    g = db_gil("A")
    restart_server(("A", "B", "S"))
    time.sleep(3)
    check("H12", "persisted_after_server_restart", db_has("A", i) == n and client_has("A", i) == n and client_gil("A") == g, (client_has("A", i), client_gil("A")))
    settle("H12", m, i)


def make_pending(sc, tag, price=1000, listings=1):
    """A real server-side pending obligation: the claim UPDATE fails, so the sale is committed and nothing is debited."""
    i = item()
    ls = [seed(i, price, age=30 - k) for k in range(listings)]
    inject("claim")
    s = Seen(tag)
    buy(tag, i, price)
    clear("claim")
    return i, ls, s


def proceeds_for(it):
    return int(one("SELECT IFNULL(SUM(quantity),0) FROM delivery_box WHERE itemsubid=%s AND itemid=65535", (it,)))


def reserved(lid, tag, price):
    return listing(lid) == (names[tag], 0, price)


def aborted(lid):
    return int(one("SELECT COUNT(*) FROM ah_purchase_abort WHERE listing_id=%s", (lid,)))


def take_box():
    pkt = lambda cmd, box, slot: bots["S"].tool("send_raw", id=0x04D, bodyHex=struct.pack("<BbbbiI16s", cmd, box, slot, -1, -1, 0, b"").hex())
    for cmd, box, slot in ((0x0E, -1, -1), (0x05, 1, -1), (0x06, 1, 0), (0x0A, 1, 0)):
        pkt(cmd, box, slot)
        time.sleep(1.5)


def bought_item():
    return q("SELECT slot, itemId FROM char_inventory WHERE charid=%%s AND location=0 AND slot>0 AND itemId IN (%s) LIMIT 1"
             % ",".join(str(k) for k in created if k != 4096), (ids["A"],))[0]


def econ():
    # E1 a pending buyer bids again
    setgil("A", 1000)
    m = money()
    i, ls, s = make_pending("E1", "A", listings=2)
    check("E1", "pending_is_a_reservation_only", obl(ls[0]) is not None and obl(ls[0])[0] == 0 and reserved(ls[0], "A", 1000)
          and proceeds_for(i) == 0 and db_gil("A") == 1000 and db_has("A", i) == 0, (obl(ls[0]), listing(ls[0])))
    check("E1", "client_not_told_bought", any("unfinished" in c for c in s.chat()) and not any("bought" in x for x in s.auc()), (s.auc(), s.chat()))
    inject("claim")
    buy("A", i, 1000)
    clear("claim")
    check("E1", "one_open_purchase", len(obls("A")) == 1 and listing(ls[1]) == ("", 0, 1000), (obls("A"), listing(ls[1])))
    settle("E1", m, i)
    open_ah("A")
    check("E5", "funded_pending_completes_on_ah_open", obl(ls[0])[0] == 3 and db_has("A", i) == 1 and db_gil("A") == 0
          and listing(ls[0])[1] == 1000 and proceeds_for(i) == 1000, (obl(ls[0]), db_gil("A"), listing(ls[0])))
    check("E5", "client_after_settlement", client_gil("A") == 0 and client_has("A", i) == 1)
    settle("E5", m, i)
    # E2 the gil is spent elsewhere while the purchase is pending
    setgil("A", 5000)
    seed_i = item()
    seed(seed_i, 10)
    buy("A", seed_i, 10)
    setgil("A", 1000)
    m = money()
    i, ls, _ = make_pending("E2", "A")
    slot, j = (int(v) for v in bought_item())
    g = db_gil("A")
    ah("A", 0x0B, price=5000, item=j, slot=slot, qty=1)    # AH listing fee spends gil
    time.sleep(3)
    fee = g - db_gil("A")
    check("E2", "gil_really_spent_elsewhere", fee > 0, fee)
    s = Seen("A")
    open_ah("A")
    check("E2", "unfunded_reservation_cancelled", obl(ls[0]) is None and listing(ls[0]) == ("", 0, 1000) and aborted(ls[0]) == 1,
          (obl(ls[0]), listing(ls[0]), aborted(ls[0])))
    check("E2", "no_charge_item_or_proceeds", db_gil("A") == g - fee and db_has("A", i) == 0 and proceeds_for(i) == 0)
    check("E2", "buyer_told_truthfully", any("cancelled" in c and "not charged" in c for c in s.chat()), s.chat())
    settle("E2", m, [i, j], fees=fee)
    i3 = item()
    l3 = seed(i3, 10)
    buy("A", i3, 10)
    check("E2", "buyer_not_blocked_afterwards", listing(l3)[1] == 10, (listing(l3), obls("A")))
    settle("E2", m, [i, i3], fees=fee)
    # E3 the seller tries to withdraw proceeds while the buyer is unpaid
    q("DELETE FROM delivery_box WHERE charid=%s", (ids["S"],))
    setgil("A", 1000)
    setgil("S", 0)
    m = money()
    i, ls, _ = make_pending("E3", "A")
    take_box()
    check("E3", "seller_cannot_withdraw_before_buyer_paid", db_gil("S") == 0 and proceeds_for(i) == 0 and obl(ls[0])[0] == 0,
          (db_gil("S"), proceeds_for(i), obl(ls[0])))
    settle("E3", m, i)
    open_ah("A")
    take_box()
    check("E3", "seller_paid_once_after_buyer_paid", db_gil("S") == 1000 and db_gil("A") == 0 and db_has("A", i) == 1, (db_gil("S"), db_gil("A")))
    take_box()
    check("E3", "no_second_payment", db_gil("S") == 1000 and proceeds_for(i) == 0, (db_gil("S"), proceeds_for(i)))
    settle("E3", m, i)
    # E6 abandoned unpaid reservation: restored by the startup sweep
    setgil("A", 1000)
    m = money()
    i, ls, _ = make_pending("E6", "A")
    for t_ in list(bots):
        drop(t_)
    Game.kill()
    q("DELETE FROM accounts_sessions")
    q("UPDATE ah_purchase_return SET created_at=created_at-400 WHERE listing_id=%s", (ls[0],))
    Game.start()
    time.sleep(3)
    check("E6", "startup_restores_abandoned_listing", obl(ls[0]) is None and listing(ls[0]) == ("", 0, 1000) and aborted(ls[0]) == 1, (obl(ls[0]), listing(ls[0])))
    login(["A", "B", "S"])
    settle("E6", m, i)
    # E7 seller payment fails after delivery, then settles exactly once
    setgil("A", 1000)
    q("DELETE FROM delivery_box WHERE charid=%s", (ids["S"],))
    m, i = money(), item()
    lid = seed(i, 1000)
    inject("proceeds")
    s = Seen("A")
    buy("A", i, 1000)
    check("E7", "buyer_charged_and_served", db_gil("A") == 0 and db_has("A", i) == 1 and any("bought" in x for x in s.auc()), s.auc())
    check("E7", "proceeds_pending_not_lost", obl(lid)[0] == 3 and reserved(lid, "A", 1000) and proceeds_for(i) == 0, (obl(lid), listing(lid)))
    settle("E7", m, i)
    clear("proceeds")
    open_ah("A")
    check("E7", "proceeds_paid_once", listing(lid)[1] == 1000 and proceeds_for(i) == 1000, (listing(lid), proceeds_for(i)))
    open_ah("A")
    check("E7", "repeat_sweep_pays_nothing_more", proceeds_for(i) == 1000)
    settle("E7", m, i)
    # E4 quarantined (uncertain) obligation
    setgil("A", 5000)
    setgil("B", 5000)
    m, i = money(), item()
    a, b = seed(i, 1000, age=20), seed(i, 1000, age=10)
    inject("additem")
    s = Seen("A")
    buy("A", i, 1000)
    clear("additem")
    check("E4", "quarantined_state4_debited_no_item", obl(a)[0] == 4 and db_gil("A") == 4000 and db_has("A", i) == 0, (obl(a), db_gil("A")))
    check("E4", "seller_not_paid_no_sale", reserved(a, "A", 1000) and proceeds_for(i) == 0, (listing(a), proceeds_for(i)))
    check("E4", "client_told_administrator_needed", any("administrator" in c for c in s.chat()), s.chat())
    check("E4", "no_success_reported", not any("bought" in x for x in s.auc()), s.auc())
    buy("A", i, 1000)
    check("E4", "no_further_purchase_while_quarantined", listing(b) == ("", 0, 1000) and db_gil("A") == 4000, (listing(b), obls("A")))
    buy("B", i, 1000)
    check("E4", "other_buyer_gets_the_other_listing_only", listing(b)[1] == 1000 and reserved(a, "A", 1000), (listing(a), listing(b)))
    settle("E4", m, i)
    clear_obligations("E4")


def crash():
    # C1..C4: kill DSGame while its statement sleeps inside a fault trigger, then restart and observe independently.
    for sc, kind, expect in (("C1-before-commit", "sale", None), ("C2-before-debit", "debit", 2), ("C3-after-debit", "additem", 2), ("C4-before-finalize", "finalize", 2)):
        setgil("A", 5000)
        m, i = money(), item()
        a, b = seed(i, 1000, age=20), seed(i, 1000, age=10)
        inject(kind, sleep=12)
        ah("A", 0x0E, price=1000, item=i, qty=1)
        reached = wait_sleeping()
        time.sleep(0.5)
        pid = Game.kill()
        check(sc, "killed_at_point", reached and pid, "pid=%s" % pid)
        wait_idle()
        time.sleep(2)
        clear(kind)
        o, gil, have = obl(a), db_gil("A"), db_has("A", i)
        note(sc, "independent observation after death: listing=%s obligation=%s gil=%d item=%d proceeds=%s" % (listing(a), o, gil, have, box_gil()))
        if expect is None:
            check(sc, "rolled_back", listing(a) == ("", 0, 1000) and o is None and gil == 5000 and have == 0)
        else:
            check(sc, "reserved_state2_seller_unpaid", o is not None and o[0] == 2 and reserved(a, "A", 1000) and proceeds_for(i) == 0, (o, listing(a)))
            want = {"C2-before-debit": (5000, 0), "C3-after-debit": (4000, 0), "C4-before-finalize": (4000, 1)}[sc]
            check(sc, "persisted_effects", (gil, have) == want, (gil, have))
        restart_server(("A", "B", "S"))
        s = Seen("A")
        open_ah("A")
        buy("A", i, 1000)                                # immediately after restart
        if expect is None:
            check(sc, "fresh_bid_after_restart_works", listing(a)[1] == 1000 and db_gil("A") == 4000)
        else:
            check(sc, "nothing_repeated_or_refunded_while_young", db_gil("A") == gil and db_has("A", i) == have and listing(b)[1] == 0, (db_gil("A"), db_has("A", i), listing(b)))
            time.sleep(125)
            s = Seen("A")
            open_ah("A")
            check(sc, "quarantined_after_age", obl(a)[0] == 4 and db_gil("A") == gil and db_has("A", i) == have, (obl(a), db_gil("A"), db_has("A", i)))
            check(sc, "client_told_administrator_needed", any("administrator" in c or "GM" in c for c in s.chat()), s.chat())
        settle(sc, m, i)
        clear_obligations(sc)
    # C6: death after delivery, before the seller is paid
    setgil("A", 5000)
    q("DELETE FROM delivery_box WHERE charid=%s", (ids["S"],))
    m, i = money(), item()
    a = seed(i, 1000)
    inject("proceeds", sleep=12)
    ah("A", 0x0E, price=1000, item=i, qty=1)
    reached = wait_sleeping()
    Game.kill()
    wait_idle()
    clear("proceeds")
    check("C6", "killed_before_seller_payment", reached and obl(a)[0] == 3 and reserved(a, "A", 1000) and proceeds_for(i) == 0 and db_gil("A") == 4000,
          (obl(a), listing(a), proceeds_for(i)))
    restart_server(("A", "B", "S"))
    time.sleep(3)
    check("C6", "startup_pays_seller_exactly_once", listing(a)[1] == 1000 and proceeds_for(i) == 1000 and db_gil("A") == 4000 and db_has("A", i) == 1,
          (listing(a), proceeds_for(i), db_gil("A"), db_has("A", i)))
    settle("C6", m, i)
    # C5: death between reservation and claim leaves a state-0 obligation; it must settle before the buyer can spend
    setgil("A", 5000)
    m, i = money(), item()
    a = seed(i, 1000)
    q("CREATE TRIGGER ahb2_claim BEFORE UPDATE ON ah_purchase_return FOR EACH ROW BEGIN IF NEW.state=1 THEN DO SLEEP(12); SIGNAL SQLSTATE '45000'; END IF; END")
    ah("A", 0x0E, price=1000, item=i, qty=1)
    reached = wait_sleeping()
    Game.kill()
    wait_idle()
    clear("claim")
    check("C5", "killed_with_state0", reached and obl(a)[0] == 0 and db_gil("A") == 5000, obl(a))
    restart_server(("A", "B", "S"))
    time.sleep(3)
    note("C5", "after relogin, before any AH packet: state=%s gil=%d item=%d" % (obl(a)[0], db_gil("A"), db_has("A", i)))
    check("C5", "settled_at_zone_in", obl(a)[0] == 3 and db_gil("A") == 4000 and db_has("A", i) == 1 and client_gil("A") == 4000 and client_has("A", i) == 1,
          (obl(a), db_gil("A"), db_has("A", i), client_gil("A"), client_has("A", i)))
    open_ah("A")
    check("C5", "settled_exactly_once", obl(a)[0] == 3 and db_gil("A") == 4000 and db_has("A", i) == 1)
    settle("C5", m, i)


def schema():
    setgil("A", 100000)
    cases = (("missing_delivery_box_trigger", "DROP TRIGGER delivery_box_insert", None),
             ("missing_buy_trigger", "DROP TRIGGER auction_house_buy", None),
             ("myisam_purchase_table", "ALTER TABLE ah_purchase_return ENGINE=MyISAM", "ALTER TABLE ah_purchase_return ENGINE=InnoDB"),
             ("myisam_delivery_box", "ALTER TABLE delivery_box ENGINE=MyISAM", "ALTER TABLE delivery_box ENGINE=InnoDB"),
             ("myisam_auction_house", "ALTER TABLE auction_house ENGINE=MyISAM", "ALTER TABLE auction_house ENGINE=InnoDB"),
             ("missing_purchase_table", "RENAME TABLE ah_purchase_return TO ahb2_hidden", "RENAME TABLE ahb2_hidden TO ah_purchase_return"),
             ("missing_abort_table", "RENAME TABLE ah_purchase_abort TO ahb2_hidden", "RENAME TABLE ahb2_hidden TO ah_purchase_abort"))
    trig = {n: q("SHOW CREATE TRIGGER " + n)[0][2] for n in ("delivery_box_insert", "auction_house_buy")}
    for name, breakit, fix in cases:
        m, i = money() if name != "missing_purchase_table" else None, item()
        lid = seed(i, 1000)
        q(breakit)
        s = Seen("A")
        g = db_gil("A")
        buy("A", i, 1000)
        check("U", name + "_refused_nothing_mutated", listing(lid) == ("", 0, 1000) and db_gil("A") == g and db_has("A", i) == 0 and
              not any("bought" in x for x in s.auc()), (listing(lid), s.auc()))
        if fix:
            q(fix)
        else:
            q(trig["delivery_box_insert" if "delivery" in name else "auction_house_buy"].split("TRIGGER", 1)[0].replace("DEFINER=`root`@`127.0.0.1`", "") +
              "TRIGGER" + trig["delivery_box_insert" if "delivery" in name else "auction_house_buy"].split("TRIGGER", 1)[1])
        if m:
            settle("U", m, i)
    have = {r[0] for r in q("SELECT trigger_name FROM information_schema.triggers WHERE trigger_schema='dsph'")}
    check("U", "schema_restored", {"delivery_box_insert", "auction_house_buy"} <= have)
    m, i = money(), item()
    lid = seed(i, 1000)
    buy("A", i, 1000)
    check("U", "healthy_again", listing(lid)[1] == 1000 and db_has("A", i) == 1)
    settle("U", m, i)


def modes():
    restart_server(("A", "S"), ah_purchase_ledger=0, ah_cancel_ledger=0)
    setgil("A", 100000)
    m, i = money(), item()
    lid = seed(i, 1000)
    s = Seen("A")
    buy("A", i, 1200)
    check("D", "legacy_path_sells_and_writes_no_obligation", listing(lid)[1] == 1200 and db_has("A", i) == 1 and db_gil("A") == 98800 and obl(lid) is None and
          any("bought" in x for x in s.auc()), (listing(lid), obl(lid), s.auc()))
    settle("D", m, i)
    # D2 legacy paths (both switches off) must leave a reserved listing alone and still cancel an ordinary one
    restart_server(("A", "S"), ah_purchase_ledger=1, ah_cancel_ledger=0)
    q("DELETE FROM auction_house WHERE seller=%s AND sale=0", (ids["S"],))
    setgil("A", 5000)
    m, i = money(), item()
    lid = seed(i, 1000)
    inject("additem")
    buy("A", i, 1000)
    clear("additem")
    check("D2", "quarantined_reservation_exists", obl(lid)[0] == 4 and reserved(lid, "A", 1000))
    restart_server(("A", "S"), ah_purchase_ledger=0, ah_cancel_ledger=0)
    open_ah("S")
    ah("S", 0x0C, slot=0)
    time.sleep(4)
    check("D2", "legacy_cancel_refuses_reserved_listing", reserved(lid, "A", 1000) and db_has("S", i) == 0, (listing(lid), db_has("S", i)))
    g = db_gil("A")
    buy("A", i, 1200)
    check("D2", "legacy_buy_skips_reserved_listing", reserved(lid, "A", 1000) and db_gil("A") == g, listing(lid))
    settle("D2", m, i)
    clear_obligations("D2")
    q("DELETE FROM auction_house WHERE seller=%s AND sale=0", (ids["S"],))
    m, i = money(), item()
    lid = seed(i, 1000)
    open_ah("S")
    ah("S", 0x0C, slot=0)
    time.sleep(4)
    check("D2", "legacy_cancel_still_works", listing(lid) is None and db_has("S", i) == 1, (listing(lid), db_has("S", i)))
    settle("D2", m, i)
    restart_server(("A",), ah_purchase_ledger=1, ah_cancel_ledger=1, ah_readonly_pages=1, ah_poc_writable=0)
    m, i = money(), item()
    lid = seed(i, 1000)
    g = db_gil("A")
    s = Seen("A")
    buy("A", i, 1000)
    check("R", "read_only_pages_refuse_purchase", listing(lid) == ("", 0, 1000) and db_gil("A") == g and db_has("A", i) == 0 and obl(lid) is None, (s.auc(), s.chat()))
    open_ah("A")
    check("R", "read_only_open_mutates_nothing", db_gil("A") == g and listing(lid) == ("", 0, 1000))
    settle("R", m, i)
    # PW enhanced configuration: writable pagination with the ledgers
    restart_server(("A", "S"), ah_purchase_ledger=1, ah_cancel_ledger=1, ah_readonly_pages=1, ah_poc_writable=1)
    setgil("A", 100000)
    q("DELETE FROM auction_house WHERE seller=%s AND sale=0 AND buyer_name IS NULL", (ids["S"],))
    m, i = money(), item()
    lid = seed(i, 1000)
    buy("A", i, 1100)
    check("PW", "ledger_purchase_under_pagination", listing(lid)[1] == 1100 and obl(lid)[0] == 3 and db_has("A", i) == 1 and db_gil("A") == 98900,
          (listing(lid), obl(lid)))
    settle("PW", m, i)
    Game.conf(ah_readonly_pages=0, ah_poc_writable=0)


try:
    if "pre" in GROUPS:
        preflight()
    Game.conf(ah_purchase_ledger=1, ah_cancel_ledger=1, ah_readonly_pages=0)
    if os.environ.get("AHB2_INNODB_INVENTORY"):          # Phase C compatibility experiment, disposable database only
        q("ALTER TABLE char_inventory ENGINE=InnoDB")
    if os.environ.get("AHB2_INDEXES"):
        for ln in open(os.path.join(ROOT, "sql", "slices", "ah-rc", "ah_indexes_up.sql"), encoding="utf8"):
            if ln.startswith("ALTER"):
                q(ln.strip().rstrip(";"))
    notes["indexes"] = sorted({r[2] for r in q("SHOW INDEX FROM auction_house")})
    notes["char_inventory_engine"] = one("SELECT engine FROM information_schema.tables WHERE table_schema='dsph' AND table_name='char_inventory'")
    Game.start()
    time.sleep(5)
    setup()
    login(["A", "B", "S"])
    for g, fn in (("pag", pagination), ("legacy", legacy_group), ("sell", sell_group), ("core", core), ("conc", conc), ("session", session), ("econ", econ), ("crash", crash), ("release", release), ("schema", schema), ("modes", modes)):
        if g not in GROUPS:
            continue
        try:
            fn()
        except Exception as e:
            import traceback
            traceback.print_exc()
            check(g, "group_completed", False, repr(e))
            for k in ("sale", "claim", "finalize", "debit", "additem"):
                clear(k)
            clear_obligations(g)
            restart_server(("A", "B", "S"), ah_purchase_ledger=1, ah_readonly_pages=0)
finally:
    try:
        logout(list(bots))
    except Exception:
        pass
    Game.kill()
    summary = {"passed": sum(r["pass"] for r in results), "failed": sum(not r["pass"] for r in results), "total": len(results),
               "unsettled_scenarios": len(unsettled)}
    json.dump({"summary": summary, "results": results, "notes": notes, "unsettled": unsettled},
              open(os.path.join(OUT, "buy2-results.json"), "w"), indent=1, default=str)
    print("SUMMARY", summary, flush=True)
sys.exit(1 if summary["failed"] else 0)
