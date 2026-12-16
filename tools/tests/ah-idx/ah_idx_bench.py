"""AH-IDX-1: query plans and timings for the DSP auction_house queries under three index sets. Disposable MariaDB only.

  py -3 tools/tests/ah-idx/ah_idx_bench.py <out.json> [rows ...]        (from the repository root; default 100000 1000000)

Sets: "shipped" (sql/auction_house.sql), "lsb" (modern LandSandBoat's secondary indexes), "proposed" (sql/slices/ah-rc).
Data is synthetic: skewed item popularity, 80% of rows sold, 20% active. Numbers compare the sets on one machine only.
"""
import json
import os
import random
import shutil
import statistics
import subprocess
import sys
import threading
import time

import mysql.connector

BIN = r"C:\Program Files\MariaDB 12.3\bin"
PORT = 33981
INST = os.path.abspath(os.path.join("tmp", "ah-idx"))
OUT = sys.argv[1]
SIZES = [int(x) for x in sys.argv[2:]] or [100000, 1000000]
PW = "i" + __import__("hashlib").sha256(os.urandom(32)).hexdigest()[:20]
ITEMS, SELLERS, NOW = 4000, 3000, int(time.time())

SETS = {
    "shipped": [],
    "lsb": ["ADD KEY idx_ah_active (buyer_name,itemid,stack,price)", "ADD KEY idx_ah_history (itemid,stack,sell_date)", "ADD KEY charid (seller)"],
}
UP = open(os.path.join("sql", "slices", "ah-rc", "ah_indexes_up.sql"), encoding="utf8").read()
DOWN = open(os.path.join("sql", "slices", "ah-rc", "ah_indexes_down.sql"), encoding="utf8").read()


def statements(text):
    lines = [ln for ln in text.splitlines() if ln.strip() and not ln.startswith("--")]
    return [s.strip() for s in "\n".join(lines).split(";") if s.strip()]


def conn(db="idx", auto=True):
    return mysql.connector.connect(host="127.0.0.1", port=PORT, user="root", password=PW, database=db, autocommit=auto)


def run(c, sql, args=()):
    k = c.cursor()
    k.execute(sql, args)
    out = k.fetchall() if k.description else k.rowcount
    k.close()
    return out


def fill(c, n):
    rnd = random.Random(7)
    run(c, "TRUNCATE auction_house")
    batch = []
    for i in range(1, n + 1):
        item = 1 + int(ITEMS * rnd.random() ** 3)            # popular items hold many rows
        sold = rnd.random() < 0.8
        listed = NOW - rnd.randrange(0, 90 * 86400 if sold else 29 * 86400)
        price = rnd.randrange(100, 100000)
        batch.append((i, item, rnd.randrange(2), 1 + rnd.randrange(SELLERS), "s", listed, price,
                      "Buyer" if sold else None, price if sold else 0, listed + 600 if sold else 0))
        if len(batch) == 5000 or i == n:
            k = c.cursor()
            k.executemany("INSERT INTO auction_house VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)", batch)
            k.close()
            batch = []
    run(c, "ANALYZE TABLE auction_house")


def queries():
    # the statements the servers issue (purchase, stock count, history, sales list, listing count, expiry batch)
    hot, rare = 1, 3000
    q = {}
    for label, item in (("popular", hot), ("rare", rare)):
        q["purchase_select_" + label] = ("SELECT id, seller, price, date FROM auction_house WHERE itemid=%d AND stack=0 AND buyer_name IS NULL "
                                         "AND sale=0 AND price<=60000 ORDER BY price ASC, date ASC, id ASC LIMIT 1" % item)
        q["legacy_purchase_pick_" + label] = ("SELECT id FROM auction_house WHERE itemid=%d AND buyer_name IS NULL AND stack=0 AND price<=60000 "
                                              "ORDER BY price LIMIT 1" % item)
        q["history_" + label] = ("SELECT sale, sell_date, seller_name, buyer_name FROM auction_house WHERE itemid=%d AND stack=0 "
                                 "AND buyer_name IS NOT NULL AND sale!=0 ORDER BY sell_date DESC LIMIT 10" % item)
        q["stock_count_" + label] = "SELECT COUNT(*) FROM auction_house WHERE itemid=%d AND stack=0 AND buyer_name IS NULL" % item
    q["sales_list"] = "SELECT itemid, price, stack, id FROM auction_house WHERE seller=17 AND sale=0 ORDER BY id ASC LIMIT 7"
    q["sales_page_10"] = "SELECT id, itemid, price, stack FROM auction_house WHERE seller=17 AND sale=0 ORDER BY id LIMIT 7 OFFSET 63"
    q["listing_count"] = "SELECT COUNT(*) FROM auction_house WHERE seller=17 AND sale=0"
    q["expiry_batch"] = ("SELECT id FROM auction_house WHERE datediff(now(),from_unixtime(date))>=25 AND buyer_name IS NULL AND sale=0 "
                         "ORDER BY id LIMIT 100")
    return q


def measure(c):
    out = {}
    for name, sql in queries().items():
        times = []
        for _ in range(15):
            t0 = time.perf_counter()
            run(c, sql)
            times.append((time.perf_counter() - t0) * 1000)
        plan = run(c, "EXPLAIN " + sql)[0]
        out[name] = {"median_ms": round(statistics.median(times), 2), "key": plan[5], "rows_estimated": int(plan[8] or 0), "extra": plan[9]}
    # rows a purchase's FOR UPDATE locks: this is what competing buyers, cancels and expiry wait on
    x = conn(auto=False)
    for label in ("popular", "rare"):
        run(x, queries()["purchase_select_" + label] + " FOR UPDATE")
        time.sleep(0.3)                                   # innodb_trx is cached for 0.1 s
        locked = run(x, "SELECT trx_rows_locked FROM information_schema.innodb_trx WHERE trx_mysql_thread_id=CONNECTION_ID()")
        out["purchase_rows_locked_" + label] = int(locked[0][0]) if locked else None
        x.rollback()
    x.close()
    return out


def workload(seconds=10, workers=8):
    stats = {"purchases": 0, "listings": 0, "errors": 0}
    lock = threading.Lock()

    def spin(w):
        rnd = random.Random(w)
        c = conn(auto=False)
        end = time.time() + seconds
        while time.time() < end:
            item = 1 + int(20 * rnd.random())               # contention on popular items
            try:
                if rnd.random() < 0.5:
                    r = run(c, "SELECT id FROM auction_house WHERE itemid=%s AND stack=0 AND buyer_name IS NULL AND sale=0 AND price<=90000 "
                               "ORDER BY price, date, id LIMIT 1 FOR UPDATE", (item,))
                    if r:
                        run(c, "UPDATE auction_house SET buyer_name='w', sale=90000, sell_date=UNIX_TIMESTAMP() WHERE id=%s", (r[0][0],))
                    key = "purchases"
                else:
                    run(c, "INSERT INTO auction_house (itemid,stack,seller,seller_name,date,price) VALUES (%s,0,%s,'w',UNIX_TIMESTAMP(),%s)",
                        (item, 1 + w, rnd.randrange(100, 100000)))
                    key = "listings"
                c.commit()
                with lock:
                    stats[key] += 1
            except mysql.connector.Error:
                c.rollback()
                with lock:
                    stats["errors"] += 1
        c.close()

    ts = [threading.Thread(target=spin, args=(w,)) for w in range(workers)]
    for t in ts:
        t.start()
    for t in ts:
        t.join()
    return {"transactions_per_second": (stats["purchases"] + stats["listings"]) // seconds, **stats}


def main():
    assert not os.path.exists(INST), "instance dir exists: refuse to reuse"
    os.makedirs(INST)
    subprocess.run([os.path.join(BIN, "mariadb-install-db.exe"), "--datadir=" + os.path.join(INST, "data"), "--port=%d" % PORT,
                    "--password=" + PW], check=True, stdout=subprocess.DEVNULL)
    server = subprocess.Popen([os.path.join(BIN, "mariadbd.exe"), "--no-defaults", "--datadir=" + os.path.join(INST, "data"), "--port=%d" % PORT,
                               "--bind-address=127.0.0.1", "--skip-name-resolve", "--innodb-buffer-pool-size=512M", "--console"],
                              stdout=open(os.path.join(INST, "server.log"), "w"), stderr=subprocess.STDOUT)
    res = {"sizes": {}}
    try:
        for _ in range(60):
            try:
                c = conn(db=None)
                break
            except mysql.connector.Error:
                time.sleep(1)
        run(c, "CREATE DATABASE idx CHARACTER SET utf8mb3")
        run(c, "USE idx")
        dump = open(os.path.join("sql", "auction_house.sql"), encoding="utf8", errors="replace").read()
        ddl = dump[dump.index("CREATE TABLE IF NOT EXISTS `auction_house`"):]
        run(c, ddl[:ddl.index(";") + 1])
        res["version"] = run(c, "SELECT VERSION()")[0][0]
        for n in SIZES:
            r = res["sizes"][str(n)] = {}
            for name in ("shipped", "lsb", "proposed"):
                fill(c, n)                                  # every set starts from identical data
                t0 = time.time()
                if name == "proposed":
                    for s in statements(UP):
                        run(c, s)
                elif SETS[name]:
                    run(c, "ALTER TABLE auction_house " + ", ".join(SETS[name]))
                run(c, "ANALYZE TABLE auction_house")
                entry = r[name] = {"build_seconds": round(time.time() - t0, 1)}
                size = run(c, "SELECT index_length FROM information_schema.tables WHERE table_schema='idx' AND table_name='auction_house'")
                entry["index_mb"] = round(size[0][0] / 1048576, 1)
                entry["queries"] = measure(c)
                entry["workload_8_clients"] = workload()
                if name == "proposed":
                    for s in statements(DOWN):
                        run(c, s)
                    left = sorted({x[2] for x in run(c, "SHOW INDEX FROM auction_house")})
                    entry["indexes_after_rollback"] = left
                for k in sorted({x[2] for x in run(c, "SHOW INDEX FROM auction_house")} - {"PRIMARY", "itemid"}):
                    run(c, "ALTER TABLE auction_house DROP KEY `%s`" % k)
                print(n, name, "done", flush=True)
    finally:
        server.terminate()
        server.wait(120)
        for _ in range(5):
            shutil.rmtree(INST, ignore_errors=True)
            if not os.path.exists(INST):
                break
            time.sleep(1)
        res["instance_removed"] = not os.path.exists(INST)
        json.dump(res, open(OUT, "w"), indent=1, default=str)


main()
