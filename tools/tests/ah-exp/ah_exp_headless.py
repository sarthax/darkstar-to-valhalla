"""AH-EXP-1 expiry qualification on a disposable DB + the real DSSearch build (no game server, no bots).
usage: py -3 -u ah_exp_headless.py <out_dir> <db_pw_file>   (AH_EXPECT=bug documents the unfixed behaviour; fixed asserts the fix)
The search server runs its expiry task every 8 s with expire_days=0. Interleavings are forced with row locks held by the harness."""
import json, os, sys, time
import mysql.connector

OUT, PWFILE = sys.argv[1:3]
os.makedirs(OUT, exist_ok=True)
PW = open(PWFILE).read().strip()
EXPECT = os.environ.get("AH_EXPECT", "fixed")
results = []


def check(sc, name, ok, detail=""):
    results.append({"scenario": sc, "check": name, "pass": bool(ok), "detail": str(detail)[:300]})
    print("%s %s/%s %s" % ("PASS" if ok else "FAIL", sc, name, str(detail)[:160]), flush=True)


def conn():
    return mysql.connector.connect(host="127.0.0.1", port=33951, user="root", password=PW, database="dsph", autocommit=True)


def q(sql, args=()):
    c = conn(); k = c.cursor(); k.execute(sql, args)
    rows = k.fetchall() if k.description else []
    k.close(); c.close()
    return rows


def listing(lid):
    return q("SELECT id, buyer_name, sale FROM auction_house WHERE id=%s", (lid,))


def box(seller, item=None):
    sql = "SELECT itemid, quantity FROM delivery_box WHERE charid=%s AND box=1"
    args = [seller]
    if item is not None:
        sql += " AND itemid=%s"; args.append(item)
    return q(sql, args)


def add(lid, seller, item=4096, price=1000):
    q("INSERT INTO auction_house (id,itemid,stack,seller,seller_name,date,price) VALUES (%s,%s,0,%s,'synth',UNIX_TIMESTAMP(),%s)", (lid, item, seller, price))


def holder(lid):
    c = conn(); c.autocommit = False
    k = c.cursor(); k.execute("SELECT id FROM auction_house WHERE id=%s FOR UPDATE", (lid,)); k.fetchall()
    return c, k


q("DELETE FROM auction_house"); q("DELETE FROM delivery_box")
q("SET GLOBAL innodb_lock_wait_timeout=60")
# R1 control: an ordinary expired listing is returned exactly once
add(8001, 9001)
time.sleep(20)
check("R1", "control_returned_once_listing_gone", listing(8001) == [] and len(box(9001, 4096)) == 1, (listing(8001), box(9001)))

# R3 non-atomic insert + delete: the listing's row is locked, so the expiry DELETE (old) or its locked re-read (new) cannot proceed
q("SET GLOBAL innodb_lock_wait_timeout=1")
add(8003, 9003)
c, k = holder(8003)
time.sleep(34)                       # several 8 s ticks while the row stays locked
held = len(box(9003, 4096))
c.rollback(); c.close()
if EXPECT == "bug":
    check("R3", "UNFIXED_item_delivered_repeatedly_while_listing_stays", held >= 2 and listing(8003) != [] , (held, listing(8003)))
else:
    check("R3", "nothing_delivered_while_row_locked", held == 0 and listing(8003) != [], (held, listing(8003)))
time.sleep(20)
if EXPECT != "bug":
    check("R3", "after_release_returned_exactly_once", listing(8003) == [] and len(box(9003, 4096)) == 1, (listing(8003), box(9003)))

# R2 purchase wins between expiry's snapshot and its delete
q("SET GLOBAL innodb_lock_wait_timeout=60")
add(8002, 9002)
c, k = holder(8002)
time.sleep(18)                       # expiry has started on this row and is waiting on our lock
k.execute("UPDATE auction_house SET buyer_name='buyer', sale=500, sell_date=UNIX_TIMESTAMP() WHERE id=8002")   # the sale (trigger pays the seller)
c.commit(); c.close()
time.sleep(22)
ret = len(box(9002, 4096)); gil = box(9002, 65535)
if EXPECT == "bug":
    check("R2", "UNFIXED_sold_listing_also_returned_to_seller", ret == 1 and len(gil) == 1, (ret, gil, listing(8002)))
else:
    check("R2", "sold_listing_not_returned_only_proceeds", ret == 0 and len(gil) == 1 and listing(8002) != [] and listing(8002)[0][1] == "buyer", (ret, gil, listing(8002)))

q("SET GLOBAL innodb_lock_wait_timeout=50")
summary = {"passed": sum(r["pass"] for r in results), "failed": sum(not r["pass"] for r in results), "total": len(results)}
json.dump({"summary": summary, "results": results, "mode": EXPECT}, open(os.path.join(OUT, "exp-%s-results.json" % EXPECT), "w"), indent=1, default=str)
print("SUMMARY", summary, flush=True)
sys.exit(1 if summary["failed"] else 0)
