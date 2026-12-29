"""Run the qualified persistence harness against the server's Lua repository on a private, disposable MariaDB.

  py -3.11 -B tools/tests/chocobo-racing-integration/test_repository.py      (from the repository root)

Reused unchanged: tools/chocobo-racing-sim/recurring/persistence/qualify.py (fault edges, fencing, deadlock,
tampering, bounded recovery, two 86,400-tick campaigns). Only the repository under test is swapped.
The native SQL binding and signer are stood in for by Python; the C++ ones are exercised on the real server.
"""
import hmac
import json
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[3]
PERSISTENCE = ROOT / "tools" / "chocobo-racing-sim" / "recurring" / "persistence"
sys.path.insert(0, str(PERSISTENCE))

import mysql.connector  # noqa: E402
from lupa.luajit21 import LuaRuntime  # noqa: E402

import qualify  # noqa: E402
from mariadb_repository import MariaDBRepository  # noqa: E402
from repository import from_lua, to_lua  # noqa: E402

BIN = Path(r"C:\Program Files\MariaDB 12.3\bin")
PORT = 33982
INSTANCE = ROOT / "tmp" / "racing-repo-db"
GLOBALS = ROOT / "scripts" / "globals" / "chocobo_racing"


class LuaRepository(MariaDBRepository):
    def __init__(self, key, fault, **conn):
        self.key = key
        self.lua = LuaRuntime(unpack_returned_tuples=True, encoding="latin-1")
        raw = mysql.connector.connect(autocommit=True, connection_timeout=5, **conn)
        self._raw = raw

        def query(sql):
            cursor = raw.cursor(raw=True)
            cursor.execute(sql.encode("latin-1"))
            rows = []
            if cursor.description:
                names = [column[0] for column in cursor.description]
                for row in cursor.fetchall():
                    rows.append({n: bytes(v).decode("latin-1") for n, v in zip(names, row) if v is not None})
            affected = max(cursor.rowcount, 0)
            cursor.close()
            return self.lua.table_from([self.lua.table_from(r) for r in rows]), affected

        g = self.lua.globals()
        g.chocoboRacingQuery = query
        g.chocoboRacingSign = lambda data: self.sign(data.encode("latin-1")).decode("latin-1")
        g.chocoboRacingVerify = lambda data, mac: hmac.compare_digest(
            self.sign(data.encode("latin-1")), mac.encode("latin-1"))
        # codec.lua insists on real Lua functions, not Python userdata
        self.lua.execute("local s, v = chocoboRacingSign, chocoboRacingVerify; "
                         "function chocoboRacingSign(d) return s(d) end; function chocoboRacingVerify(d, m) return v(d, m) end")
        codec = g.dofile((GLOBALS / "codec.lua").as_posix())
        module = g.dofile((GLOBALS / "repository.lua").as_posix())
        self.repo = module.new(self.lua.table_from({
            "query": query, "codec": codec, "sign": g.chocoboRacingSign, "prefix": "",
            "fault": (lambda edge: fault(edge)) if fault else None,
        }))
        try:
            self.repo.init()
        except Exception as error:
            raw.close()
            raise ValueError(str(error))
        super().__init__(key, fault=fault, **conn)

    def close(self):
        super().close()
        self._raw.close()

    def _call(self, name, *args):
        try:
            result = self.repo[name](*(to_lua(self.lua, a) for a in args))
        except Exception as error:          # Lua assertion (or the query it made) failed
            raise ValueError(str(error))
        if isinstance(result, tuple):
            return tuple(from_lua(item) for item in result)
        return from_lua(result)

    def load(self, key):
        return self._call("load", key)

    def publish(self, draft):
        record, created = self._call("publish", draft)
        return record, created

    def claim(self, key, simulator_version, now, retry=False):
        result = self._call("claim", key, simulator_version, now, retry)
        return result if isinstance(result, tuple) else (result, None)

    def commit(self, key, token, result, now):
        return self._call("commit", key, token, result, now)

    def finish(self, race, now):
        return self._call("finish", race, now)

    def due(self, version, before):
        races = self._call("due", version, before)
        return [races[i] for i in sorted(races)]

    def watermark(self, version):
        return self._call("watermark", version)

    def observe(self, version, now):
        return self._call("observe", version, now)

    def checkpoint(self, version, now):
        self._call("checkpoint", version, now)


def open_repository(path, integrity_key=qualify.KEY, fault=None):
    with open(os.environ["CQR_MARIADB_SECRETS"], encoding="utf-8") as stream:
        s = json.load(stream)
    key = bytes.fromhex(s["integrity_key_hex"]) if integrity_key == qualify.KEY else integrity_key
    return LuaRepository(key, fault, host=s["host"], port=s["port"], user=s["user"], password=s["password"], database=s["database"])


qualify.open_repository = open_repository
qualify.__file__ = str(Path(__file__).resolve())            # crash-edge children run this file


def main():
    assert not INSTANCE.exists(), "instance directory exists: refuse to reuse"
    INSTANCE.mkdir(parents=True)
    password = "r" + os.urandom(12).hex()
    subprocess.run([str(BIN / "mariadb-install-db.exe"), "--datadir=%s" % (INSTANCE / "data"), "--port=%d" % PORT,
                    "--password=" + password], check=True, stdout=subprocess.DEVNULL)
    log = open(INSTANCE / "server.log", "w")
    server = subprocess.Popen([str(BIN / "mariadbd.exe"), "--no-defaults", "--datadir=%s" % (INSTANCE / "data"), "--port=%d" % PORT,
                               "--bind-address=127.0.0.1", "--skip-name-resolve", "--console"], stdout=log, stderr=subprocess.STDOUT)
    try:
        for _ in range(60):
            try:
                c = mysql.connector.connect(host="127.0.0.1", port=PORT, user="root", password=password, autocommit=True)
                break
            except mysql.connector.Error:
                time.sleep(1)
        cursor = c.cursor()

        def fresh():
            cursor.execute("DROP DATABASE IF EXISTS racing")
            cursor.execute("CREATE DATABASE racing")
            cursor.execute("USE racing")
            sql = (PERSISTENCE / "mariadb.sql").read_text(encoding="utf-8")
            for statement in sql.split(";"):
                body = "\n".join(ln for ln in statement.splitlines() if not ln.startswith("--")).strip()
                if body:
                    cursor.execute(body)

        fresh()
        secrets_file = INSTANCE / "secrets.json"
        secrets_file.write_text(json.dumps({"host": "127.0.0.1", "port": PORT, "user": "root", "password": password,
                                            "database": "racing", "integrity_key_hex": os.urandom(32).hex()}))
        os.environ["CQR_MARIADB_SECRETS"] = str(secrets_file)
        os.environ["CQR_MARIADB_RUN_ID"] = os.urandom(4).hex()
        from tempfile import TemporaryDirectory
        with TemporaryDirectory(dir=INSTANCE) as name:
            directory = Path(name)
            try:
                for step in (qualify.crash_matrix, qualify.conflicts, qualify.mariadb_deadlock_and_cache_revision,
                             qualify.identities_and_integrity, qualify.bounded_recovery, qualify.quiet_cursor):
                    step(directory)
                assert (qualify.campaign(directory / "baseline.sqlite", False)
                        == qualify.campaign(directory / "restarts.sqlite", True))
                print("PASS all 98 published field snapshots match across campaigns")
            finally:
                for session in tuple(qualify.Session.opened):
                    session.close()
    finally:
        server.terminate()
        server.wait(120)
        log.close()
        shutil.rmtree(INSTANCE, ignore_errors=True)
        print("instance removed:", not INSTANCE.exists())


if __name__ == "__main__":
    if sys.argv[1:2] == ["child"]:
        session = qualify.Session(Path(sys.argv[2]), crash=sys.argv[4], report_invocations=True)
        session.tick(int(sys.argv[3]))
        raise AssertionError("fault did not fire: " + sys.argv[4])
    main()
