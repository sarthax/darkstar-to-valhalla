"""AH-GIL-1 Phase C: what an InnoDB char_inventory would and would not give. Disposable MariaDB only.

  py -3 tools/tests/ah-gil-1/innodb_feasibility.py <out.json>          (run from the repository root)

Imports the real sql/char_inventory.sql twice (MyISAM as shipped, and converted), then measures: rollback behaviour of a
combined debit + ledger transaction, process death of the client mid-transaction, the absolute-quantity overwrite the game
server performs, lock waits, and single-row update throughput.
"""
import json
import os
import shutil
import subprocess
import sys
import threading
import time

import mysql.connector

BIN = r"C:\Program Files\MariaDB 12.3\bin"
PORT = 33971
INST = os.path.abspath(os.path.join("tmp", "ah-gil-innodb"))
OUT = sys.argv[1]
PW = "g" + __import__("hashlib").sha256(os.urandom(32)).hexdigest()[:20]
res = {}


def conn(auto=True, db="gil"):
    return mysql.connector.connect(host="127.0.0.1", port=PORT, user="root", password=PW, database=db, autocommit=auto)


def run(c, sql, args=()):
    k = c.cursor()
    k.execute(sql, args)
    rows = k.fetchall() if k.description else []
    n = k.rowcount
    k.close()
    return rows if rows else n


def gil(c, t):
    return run(c, "SELECT quantity FROM %s WHERE charid=1 AND location=0 AND slot=0" % t)[0][0]


def main():
    assert not os.path.exists(INST), "instance dir exists: refuse to reuse"
    os.makedirs(INST)
    subprocess.run([os.path.join(BIN, "mariadb-install-db.exe"), "--datadir=" + os.path.join(INST, "data"), "--port=%d" % PORT,
                    "--password=" + PW], check=True, stdout=subprocess.DEVNULL)
    server = subprocess.Popen([os.path.join(BIN, "mariadbd.exe"), "--no-defaults", "--datadir=" + os.path.join(INST, "data"),
                               "--port=%d" % PORT, "--bind-address=127.0.0.1", "--skip-name-resolve", "--console"],
                              stdout=open(os.path.join(INST, "server.log"), "w"), stderr=subprocess.STDOUT)
    try:
        for _ in range(60):
            try:
                c = conn(db=None)
                break
            except mysql.connector.Error:
                time.sleep(1)
        run(c, "CREATE DATABASE gil CHARACTER SET utf8mb3")
        run(c, "USE gil")
        dump = open(os.path.join("sql", "char_inventory.sql"), encoding="utf8", errors="replace").read()
        ddl = dump[dump.index("CREATE TABLE `char_inventory`"):]
        ddl = ddl[:ddl.index(";") + 1]
        run(c, ddl.replace("`char_inventory`", "inv_myisam"))
        run(c, ddl.replace("`char_inventory`", "inv_innodb").replace("ENGINE=MyISAM", "ENGINE=InnoDB"))
        run(c, "CREATE TABLE ledger (id INT PRIMARY KEY, state INT) ENGINE=InnoDB")
        tables = ("inv_myisam", "inv_innodb")
        res["version"] = run(c, "SELECT VERSION()")[0][0]
        res["flush_log_at_trx_commit"] = run(c, "SELECT @@innodb_flush_log_at_trx_commit")[0][0]
        for t in tables:
            run(c, "INSERT INTO %s (charid,location,slot,itemId,quantity) VALUES (1,0,0,65535,1000)" % t)
        for t in tables:
            r = res.setdefault(t, {})
            # 1. combined transaction rolled back
            x = conn(auto=False)
            run(x, "INSERT INTO ledger VALUES (1,3)")
            run(x, "UPDATE %s SET quantity=quantity-400 WHERE charid=1 AND slot=0 AND quantity>=400" % t)
            x.rollback()
            x.close()
            r["rollback"] = {"gil_after": gil(c, t), "ledger_rows": run(c, "SELECT COUNT(*) FROM ledger")[0][0]}
            run(c, "UPDATE %s SET quantity=1000 WHERE charid=1 AND slot=0" % t)
            # 2. client process dies holding the transaction
            code = ("import mysql.connector,time;c=mysql.connector.connect(host='127.0.0.1',port=%d,user='root',password='%s',database='gil');"
                    "k=c.cursor();k.execute('INSERT INTO ledger VALUES (2,3)');"
                    "k.execute('UPDATE %s SET quantity=quantity-400 WHERE charid=1 AND slot=0');print('ready',flush=True);time.sleep(60)") % (PORT, PW, t)
            p = subprocess.Popen([sys.executable, "-c", code], stdout=subprocess.PIPE, text=True)
            assert p.stdout.readline().strip() == "ready"
            p.kill()
            p.wait(30)
            time.sleep(2)
            r["client_death"] = {"gil_after": gil(c, t), "ledger_rows": run(c, "SELECT COUNT(*) FROM ledger")[0][0]}
            run(c, "DELETE FROM ledger")
            run(c, "UPDATE %s SET quantity=1000 WHERE charid=1 AND slot=0" % t)
            # 3. the server writes the in-memory balance as an absolute value on a second, autocommit connection
            x = conn(auto=False)
            run(x, "UPDATE %s SET quantity=quantity-400 WHERE charid=1 AND slot=0" % t)
            waited = []

            def game_write():
                g = conn()
                t0 = time.time()
                run(g, "UPDATE %s SET quantity=1100 WHERE charid=1 AND location=0 AND slot=0" % t)   # memory said 1000, +100
                waited.append(round(time.time() - t0, 2))
                g.close()

            th = threading.Thread(target=game_write)
            th.start()
            time.sleep(1.5)
            x.commit()
            x.close()
            th.join(30)
            r["absolute_overwrite"] = {"blocked_seconds": waited[0], "gil_after": gil(c, t), "debit_lost": gil(c, t) == 1100}
            # 4. throughput, autocommit single-row absolute updates (what UpdateItem does)
            run(c, "DELETE FROM %s WHERE charid<>1" % t)
            for n in range(2, 66):
                run(c, "INSERT INTO %s (charid,location,slot,itemId,quantity) VALUES (%%s,0,0,65535,1)" % t, (n,))
            for workers in (1, 8):
                done = []

                def spin(w):
                    g = conn()
                    end = time.time() + 5
                    n = 0
                    while time.time() < end:
                        run(g, "UPDATE %s SET quantity=%%s WHERE charid=%%s AND location=0 AND slot=0" % t, (n, 2 + (w * 8 + n % 8) % 64))
                        n += 1
                    done.append(n)
                    g.close()

                ts = [threading.Thread(target=spin, args=(w,)) for w in range(workers)]
                for th in ts:
                    th.start()
                for th in ts:
                    th.join()
                r["updates_per_second_%d_clients" % workers] = sum(done) // 5
    finally:
        server.terminate()
        server.wait(60)
        for _ in range(5):
            shutil.rmtree(INST, ignore_errors=True)
            if not os.path.exists(INST):
                break
            time.sleep(1)
        res["instance_removed"] = not os.path.exists(INST)
    json.dump(res, open(OUT, "w"), indent=1)
    print(json.dumps(res, indent=1))


main()
