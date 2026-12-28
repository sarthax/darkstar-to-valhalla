"""Retire only the verified Chocobo Racing qualification schema and worker."""
import getpass
import json
import os
import re
from datetime import datetime, timezone
from pathlib import Path

import mysql.connector

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
STATE = ROOT / "tmp" / "chocobo-racing-mariadb-1"
EVIDENCE = ROOT / "docs" / "slices" / "chocobo-racing-mariadb-1" / "evidence"
EXPECTED_TABLES = ["clock", "configuration", "race"]
REQUIRED_PROOF = (
    "PASS InnoDB deadlock victim rollback",
    "PASS all 98 published field snapshots match across campaigns",
)


def main():
    receipt_path = EVIDENCE / "bootstrap-receipt.json"
    proof_path = EVIDENCE / "mariadb-qualification-final.log"
    if not receipt_path.is_file() or not proof_path.is_file():
        raise RuntimeError("retained bootstrap receipt or final qualification log is missing")
    proof = proof_path.read_text(encoding="utf-16")
    if any(line not in proof for line in REQUIRED_PROOF):
        raise RuntimeError("complete successful qualification proof is required before cleanup")
    receipt = json.loads(receipt_path.read_text(encoding="utf-8"))
    schema, user, user_host = receipt["schema"], receipt["worker"], receipt["worker_host"]
    if (not re.fullmatch(r"qualification_chocobo_racing_[0-9a-f]{12}", schema)
            or not re.fullmatch(r"cqrq_[0-9a-f]{12}", user)
            or user_host != "127.0.0.1"):
        raise RuntimeError("resource names do not match this experiment's generated prefixes")

    admin_password = (
        os.environ.get("CQR_MARIADB_ADMIN_PASSWORD")
        or getpass.getpass("Local MariaDB administrator password: ")
    )
    cn = mysql.connector.connect(host="127.0.0.1", port=3306, user="root",
                                 password=admin_password, connection_timeout=5,
                                 autocommit=True)
    try:
        cur = cn.cursor()
        cur.execute("SELECT VERSION(), @@hostname, @@port")
        server_version, hostname, port = cur.fetchone()
        if (server_version, hostname, port) != (
            receipt["server_version"], receipt["hostname"], receipt["port"]
        ):
            raise RuntimeError("MariaDB service identity changed since qualification")

        cur.execute("SELECT TABLE_NAME, ENGINE FROM information_schema.TABLES "
                    "WHERE TABLE_SCHEMA=%s ORDER BY TABLE_NAME", (schema,))
        inventory = cur.fetchall()
        if inventory != [(name, "InnoDB") for name in EXPECTED_TABLES]:
            raise RuntimeError(f"qualification schema inventory changed: {inventory!r}")
        schema_columns = {
            "ROUTINES": "ROUTINE_SCHEMA",
            "TRIGGERS": "TRIGGER_SCHEMA",
            "EVENTS": "EVENT_SCHEMA",
        }
        for catalog, column in schema_columns.items():
            cur.execute(f"SELECT COUNT(*) FROM information_schema.{catalog} "
                        f"WHERE {column}=%s", (schema,))
            if cur.fetchone()[0] != 0:
                raise RuntimeError(f"unexpected experiment schema objects in {catalog}")

        counts = {}
        for table in EXPECTED_TABLES:
            cur.execute(f"SELECT COUNT(*) FROM `{schema}`.`{table}`")
            counts[table] = cur.fetchone()[0]
        cur.execute(f"SHOW GRANTS FOR '{user}'@'{user_host}'")
        grants = [row[0] for row in cur.fetchall()]
        schema_grant = f"GRANT ALL PRIVILEGES ON `{schema}`.*"
        if len(grants) != 2 or not any(g.startswith(schema_grant) for g in grants) or any(
            not g.startswith("GRANT USAGE ON *.*") and not g.startswith(schema_grant)
            for g in grants
        ):
            raise RuntimeError(f"worker grants exceed the experiment schema: {grants!r}")

        cur.execute("SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME=%s",
                    (schema,))
        if cur.fetchone() is None:
            raise RuntimeError("experiment schema disappeared before cleanup")
        cur.execute("SELECT User,Host FROM mysql.user WHERE User=%s AND Host=%s",
                    (user, user_host))
        if cur.fetchone() is None:
            raise RuntimeError("experiment worker identity disappeared before cleanup")

        # Exact generated names were verified above; never use wildcard cleanup.
        cur.execute(f"DROP DATABASE `{schema}`")
        cur.execute(f"DROP USER '{user}'@'{user_host}'")
        cur.execute("SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME=%s",
                    (schema,))
        if cur.fetchone() is not None:
            raise RuntimeError("experiment schema remains after cleanup")
        cur.execute("SELECT User,Host FROM mysql.user WHERE User=%s AND Host=%s",
                    (user, user_host))
        if cur.fetchone() is not None:
            raise RuntimeError("experiment worker remains after cleanup")
    finally:
        cn.close()

    secret_path = STATE / "worker-secrets.json"
    if secret_path.is_file():
        secret_path.unlink()
    cleanup = {
        "cleaned_at_utc": datetime.now(timezone.utc).isoformat(),
        "server_version": server_version, "hostname": hostname, "port": port,
        "schema_removed": schema, "worker_removed": f"{user}@{user_host}",
        "pre_cleanup_table_rows": counts, "all_tables_were_innodb": True,
        "schema_objects_removed": EXPECTED_TABLES,
        "remaining_experiment_secrets": [],
        "qualification_evidence_retained": True,
    }
    (EVIDENCE / "cleanup-receipt.json").write_text(
        json.dumps(cleanup, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(cleanup, indent=2))


if __name__ == "__main__":
    main()
