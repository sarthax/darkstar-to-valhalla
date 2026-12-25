"""Real DSGame + private disposable MariaDB. Never touches another server or database.

  py -3.11 -B tools/tests/chocobo-racing-integration/live_racing.py <DSGame.exe>   (from the repository root)

Uses db port 33983 and map udp 56345. Stops only the processes it starts.
"""
import collections
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

import mysql.connector

ROOT = Path(__file__).resolve().parents[3]
BIN = Path(r"C:\Program Files\MariaDB 12.3\bin")
DB_PORT, MAP_PORT = 33983, 56345
BASE = ROOT / "tmp" / "racing-live"
RUN = BASE / "run"
EXE = Path(sys.argv[1]).resolve()
MIGRATION = ROOT / "sql" / "slices" / "chocobo-racing" / "001_create_runtime_schema.sql"
# 30 s races: field two slots ahead, start 8 s and finish 20 s into the slot
FAST = {"period": 30, "registration_open": 1, "registration_close": 2, "betting_close": 4, "betting_close_notice": 6,
        "start": 8, "finish": 20}
results = []


def check(ok, label, detail=""):
    results.append(bool(ok))
    print(("PASS " if ok else "FAIL ") + label + (("  [" + str(detail) + "]") if detail != "" else ""), flush=True)


def statements(path):
    for part in path.read_text(encoding="utf-8").split(";"):
        body = "\n".join(line for line in part.splitlines() if not line.startswith("--")).strip()
        if body:
            yield body


def main():
    assert not BASE.exists(), "tmp/racing-live exists: refuse to reuse"
    (RUN / "conf").mkdir(parents=True)
    (RUN / "log").mkdir()
    password = "r" + os.urandom(12).hex()
    subprocess.run([str(BIN / "mariadb-install-db.exe"), "--datadir=%s" % (BASE / "data"), "--port=%d" % DB_PORT,
                    "--password=" + password], check=True, stdout=subprocess.DEVNULL)
    db_log = open(BASE / "mariadb.log", "w")
    db = subprocess.Popen([str(BIN / "mariadbd.exe"), "--no-defaults", "--datadir=%s" % (BASE / "data"), "--port=%d" % DB_PORT,
                           "--bind-address=127.0.0.1", "--skip-name-resolve", "--default-storage-engine=InnoDB",
                           "--max-allowed-packet=256M", "--console"], stdout=db_log, stderr=subprocess.STDOUT)
    server = None
    try:
        for _ in range(60):
            try:
                connection = mysql.connector.connect(host="127.0.0.1", port=DB_PORT, user="root", password=password, autocommit=True)
                break
            except mysql.connector.Error:
                time.sleep(1)
        cursor = connection.cursor()

        def sql(statement):
            cursor.execute(statement)
            return cursor.fetchall() if cursor.description else []

        sql("CREATE DATABASE dsph CHARACTER SET utf8mb3")
        client = [str(BIN / "mariadb.exe"), "-h127.0.0.1", "-P%d" % DB_PORT, "-uroot", "-p" + password, "--max-allowed-packet=256M", "dsph"]
        errors = []
        for path in sorted((ROOT / "sql").glob("*.sql")):
            with open(path, "rb") as stream:
                if subprocess.run(client, stdin=stream, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode:
                    errors.append(path.name)
        print("base import errors:", errors)
        sql("USE dsph")
        sql("UPDATE zone_settings SET zoneip='127.0.0.1', zoneport=1")
        sql("UPDATE zone_settings SET zoneport=%d WHERE zoneid=230" % MAP_PORT)
        gameplay_tables = sorted(row[0] for row in sql("SHOW TABLES"))

        conf = (ROOT / "conf" / "map_darkstar.conf").read_text(encoding="utf8")
        for key, value in {"mysql_host": "127.0.0.1", "mysql_port": DB_PORT, "mysql_login": "root", "mysql_password": password,
                           "mysql_database": "dsph", "map_port": MAP_PORT, "msg_server_port": 55903}.items():
            conf, count = re.subn(r"(?m)^(\s*%s\s*:\s*).*$" % key, lambda m: m.group(1) + str(value), conf)
            assert count, key
        conf = re.sub(r"(?m)^\s*chocobo_racing_.*$", "", conf)
        for name in ("packet_darkstar_tcp", "packet_darkstar_udp", "server_message", "server_message_fr", "lan_config"):
            source = ROOT / "conf" / (name + ".conf")
            if source.exists():
                shutil.copy(source, RUN / "conf")
        shutil.copy(EXE, RUN / "DSGame-server_64.exe")
        for name in ("libmariadb64.dll", "lua51_64.dll", "libzmq_64.dll", "libzmq-d_64.dll", "compress.dat", "decompress.dat"):
            if (ROOT / name).exists():
                shutil.copy(ROOT / name, RUN)
        for name in ("scripts", "navmeshes"):
            subprocess.run(["cmd", "/c", "mklink", "/J", str(RUN / name), str(ROOT / name)], check=True, stdout=subprocess.DEVNULL)

        key = "k" + os.urandom(24).hex()
        boots = [0]

        def start(enabled, integrity_key=key):
            nonlocal server
            lines = []
            if enabled is not None:
                lines = ["chocobo_racing_enabled: %d" % enabled, "chocobo_racing_integrity_key: " + integrity_key]
                lines += ["chocobo_racing_%s: %d" % item for item in FAST.items()]
            (RUN / "conf" / "map_darkstar.conf").write_text(conf + "\n" + "\n".join(lines) + "\n", encoding="utf8")
            boots[0] += 1
            out = BASE / ("map%d.log" % boots[0])
            server = subprocess.Popen([str(RUN / "DSGame-server_64.exe")], cwd=RUN, stdout=open(out, "w"), stderr=subprocess.STDOUT)
            for _ in range(180):
                text = out.read_text(errors="replace")
                if "ready to work" in text:
                    return out
                assert server.poll() is None, "map server exited:\n" + text[-2000:]
                time.sleep(1)
            raise AssertionError("map server not ready:\n" + out.read_text(errors="replace")[-2000:])

        def stop():
            nonlocal server
            if server:
                server.kill()
                server.wait(30)
                server = None

        def racing(out):
            return [line for line in out.read_text(errors="replace").splitlines() if "racing" in line.lower()]

        def states():
            return {int(n): (s, int(r)) for n, s, r in sql("SELECT number, status, revision FROM circuit_race")}

        def wait(predicate, seconds, label):
            deadline = time.time() + seconds
            while time.time() < deadline:
                if predicate():
                    return True
                time.sleep(1)
            print("timeout waiting for", label, collections.Counter(s for s, _ in states().values()))
            return False

        def count(status):
            return sum(s == status for s, _ in states().values())

        # disabled by default, without any racing schema
        out = start(None)
        time.sleep(5)
        check(server.poll() is None and not racing(out), "default configuration: racing inactive", racing(out)[:3])
        check(sorted(row[0] for row in sql("SHOW TABLES")) == gameplay_tables, "default configuration creates no table")
        stop()

        out = start(1)
        check(server.poll() is None and any("schema is missing" in line for line in racing(out)),
              "enabled without the migration: fails closed, map server keeps running", racing(out)[-2:])
        stop()

        for _ in range(2):  # idempotent
            for statement in statements(MIGRATION):
                sql(statement)
        check(sorted(row[0] for row in sql("SHOW TABLES")) == sorted(gameplay_tables + [
            "circuit_clock", "circuit_configuration", "circuit_race", "circuit_schema_version"]),
            "migration applies twice and adds only the four racing tables")

        out = start(1)
        check(any("service started" in line for line in racing(out)), "enabled with the migration: service starts", racing(out)[:4])
        check(wait(lambda: count("completed") >= 3, 180, "3 completed races"), "races publish, run and complete on their own", dict(collections.Counter(s for s, _ in states().values())))
        check(not [line for line in racing(out) if ("fail" in line.lower() or "error" in line.lower()) and "counters stay closed" not in line], "no racing errors while running",
              [line for line in racing(out) if "fail" in line.lower()][:3])
        fields = dict(sql("SELECT number, SHA2(payload,256) FROM circuit_race WHERE status='completed'"))

        # drop the racing connection (the map server's other connection stays)
        sql("SELECT 1")
        victims = [row[0] for row in sql("SELECT id FROM information_schema.processlist WHERE db='dsph' AND id<>CONNECTION_ID()")]
        for victim in victims:
            try:
                sql("KILL %d" % victim)
            except mysql.connector.Error:
                pass
        done = count("completed")
        check(wait(lambda: count("completed") >= done + 2, 150, "races after connection loss"),
              "racing continues after its database connections are killed", len(victims))

        # abrupt stop between a start and its finish
        check(wait(lambda: count("result_generated") >= 1, 90, "a committed, unfinished result"), "a result is committed before the finish")
        pending = [n for n, (s, _) in states().items() if s == "result_generated"]
        stop()
        time.sleep(75)
        out = start(1)
        check(wait(lambda: all(states()[n][0] == "completed" for n in pending), 90, "pending result completion"),
              "after a kill and 75 s outage the committed result completes unchanged", pending)
        done = count("completed")
        check(wait(lambda: count("completed") >= done + 2, 150, "races after restart"), "new races run after restart")
        after = dict(sql("SELECT number, SHA2(payload,256) FROM circuit_race"))
        check(all(after[n] == digest for n, digest in fields.items()), "completed races are never rewritten", len(fields))
        numbers = sorted(states())
        check(len(numbers) == len(set(numbers)) and not sql("SELECT 1 FROM circuit_race WHERE quarantined<>0"),
              "one row per race, none quarantined", dict(collections.Counter(s for s, _ in states().values())))
        stop()

        before = sql("SELECT number, status, revision, SHA2(payload,256) FROM circuit_race ORDER BY number")
        out = start(1, "x" * 40)
        time.sleep(20)
        check(server.poll() is None and any("integrity key" in line for line in racing(out))
              and sql("SELECT number, status, revision, SHA2(payload,256) FROM circuit_race ORDER BY number") == before,
              "wrong integrity key: service stays off, rows untouched", racing(out)[-2:])
        stop()

        out = start(0)
        time.sleep(20)
        check(sql("SELECT number, status, revision, SHA2(payload,256) FROM circuit_race ORDER BY number") == before,
              "disabling stops all racing writes and keeps history")
        stop()
    finally:
        if server:
            server.kill()
            server.wait(30)
        db.terminate()
        db.wait(120)
        db_log.close()
        keep = ROOT / "tmp" / "racing-live-logs"
        keep.mkdir(exist_ok=True)
        for path in BASE.glob("map*.log"):
            shutil.copy(path, keep)
        for name in ("scripts", "navmeshes"):
            if (RUN / name).exists():
                os.rmdir(RUN / name)  # removes the junction only
        shutil.rmtree(BASE, ignore_errors=True)
        print("instance removed:", not BASE.exists())
    print("%d/%d" % (sum(results), len(results)))
    sys.exit(0 if results and all(results) else 1)


main()
