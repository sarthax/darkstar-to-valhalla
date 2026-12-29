"""Create an isolated, schema-limited MariaDB qualification fixture."""
import getpass
import hmac
import json
import os
import re
import secrets
from datetime import datetime, timezone
from pathlib import Path

import mysql.connector

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
STATE = ROOT / "tmp" / "chocobo-racing-mariadb-1"
def main():
    STATE.mkdir(parents=True, exist_ok=True)
    if any(STATE.iterdir()):
        raise RuntimeError(f"qualification state directory is not empty; refusing reuse: {STATE}")
    schema = "qualification_chocobo_racing_" + secrets.token_hex(6)
    username = "cqrq_" + secrets.token_hex(6)
    password = secrets.token_urlsafe(30)
    integrity_key = secrets.token_bytes(32)
    admin_password = (
        os.environ.get("CQR_MARIADB_ADMIN_PASSWORD")
        or getpass.getpass("Local MariaDB administrator password: ")
    )
    admin = mysql.connector.connect(
        host="127.0.0.1", port=3306, user="root", password=admin_password,
        connection_timeout=5, autocommit=True,
    )
    try:
        cur = admin.cursor()
        cur.execute("SELECT VERSION(), @@hostname, @@port, CURRENT_USER()")
        server_version, hostname, port, administrator = cur.fetchone()
        cur.execute("SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME=%s",
                    (schema,))
        if cur.fetchone() is not None:
            raise RuntimeError("random qualification schema already exists; refusing reuse")
        cur.execute("SELECT User,Host FROM mysql.user WHERE User=%s", (username,))
        if cur.fetchone() is not None:
            raise RuntimeError("random qualification user already exists; refusing reuse")
        cur.execute(f"CREATE DATABASE `{schema}` CHARACTER SET utf8mb4 COLLATE utf8mb4_bin")
        cur.execute(f"CREATE USER '{username}'@'127.0.0.1' IDENTIFIED BY %s", (password,))
        cur.execute(f"GRANT ALL PRIVILEGES ON `{schema}`.* TO '{username}'@'127.0.0.1'")
        cur.execute(f"SHOW GRANTS FOR '{username}'@'127.0.0.1'")
        grants = [row[0] for row in cur.fetchall()]
    finally:
        admin.close()

    worker = mysql.connector.connect(
        host="127.0.0.1", port=3306, user=username, password=password,
        database=schema, connection_timeout=5, autocommit=True,
    )
    try:
        cur = worker.cursor()
        source = re.sub(r"(?m)^\s*--.*$", "", (HERE / "mariadb.sql").read_text(encoding="utf-8"))
        statements = source.split(";")
        for statement in statements:
            sql = statement.strip()
            if sql:
                cur.execute(sql)
                cur.close()
                cur = worker.cursor()
        cur = worker.cursor()
        cur.execute("INSERT INTO configuration(key_check) VALUES(%s)",
                    (hmac.digest(integrity_key, b"offline-circuit-record-v1\0key-check",
                                 "sha256"),))
        cur.close()
        cur = worker.cursor()
        cur.execute("SELECT DATABASE(), CURRENT_USER()")
        actual_schema, actual_user = cur.fetchone()
        if actual_schema != schema or actual_user != username + "@127.0.0.1":
            raise RuntimeError("worker identity/schema verification failed")
        cur.execute("SELECT TABLE_NAME, ENGINE FROM information_schema.TABLES "
                    "WHERE TABLE_SCHEMA=%s ORDER BY TABLE_NAME", (schema,))
        engines = cur.fetchall()
        expected = [("clock", "InnoDB"), ("configuration", "InnoDB"), ("race", "InnoDB")]
        if engines != expected:
            raise RuntimeError(f"schema inventory/engine mismatch: {engines!r}")
        try:
            cur.execute("SELECT charid FROM dspdb_fresh.chars LIMIT 0")
        except mysql.connector.Error:
            worker.rollback()
        else:
            raise RuntimeError("schema-restricted worker unexpectedly accessed dspdb_fresh")
    finally:
        worker.close()

    credential_path = STATE / "worker-secrets.json"
    credential_path.write_text(json.dumps({
        "host": "127.0.0.1", "port": 3306, "database": schema,
        "user": username, "password": password, "integrity_key_hex": integrity_key.hex(),
    }, indent=2) + "\n", encoding="utf-8")
    receipt = {
        "created_at_utc": datetime.now(timezone.utc).isoformat(),
        "server_version": server_version, "hostname": hostname, "port": port,
        "administrator": administrator, "schema": schema, "worker": username,
        "worker_host": "127.0.0.1", "exclusive_new_schema": True,
        "worker_cannot_read_dspdb_fresh": True,
        "grants": grants,
        "tables_and_engines": engines,
        "secret_file": str(credential_path),
    }
    (STATE / "bootstrap-receipt.json").write_text(
        json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(receipt, indent=2))


if __name__ == "__main__":
    main()
