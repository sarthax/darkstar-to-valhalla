"""MariaDB/InnoDB implementation of the offline racing repository contract."""
import mysql.connector
import hmac

from repository import INPUTS, RECOVERY_LIMIT, Repository, check_publication, decode


class _Row(dict):
    """Dictionary row that also supports sqlite.Row-style numeric indexing."""
    def __init__(self, values):
        super().__init__(values)
        self._values = tuple(values.values())

    def __getitem__(self, key):
        return self._values[key] if isinstance(key, int) else super().__getitem__(key)

    def __iter__(self):
        return iter(self._values)


class _Cursor:
    def __init__(self, cursor):
        self.cursor = cursor

    @property
    def rowcount(self):
        count = self.cursor.rowcount
        self.cursor.close()
        return count

    def fetchone(self):
        row = self.cursor.fetchone()
        self.cursor.close()
        return _Row(row) if row is not None else None

    def fetchall(self):
        rows = self.cursor.fetchall()
        self.cursor.close()
        return [_Row(row) for row in rows]


class _Connection:
    def __init__(self, connection):
        self.connection = connection

    def execute(self, statement, params=()):
        cursor = self.connection.cursor(dictionary=True)
        cursor.execute(statement.replace("?", "%s"), params)
        return _Cursor(cursor)


class MariaDBRepository(Repository):
    """Repository API with row locks and monotonically increasing DB revisions."""

    def __init__(self, integrity_key, *, host, port, user, password, database, fault=None):
        if len(integrity_key) < 32:
            raise ValueError("use at least 32 bytes of external integrity key material")
        self.key = integrity_key
        self.fault = fault or (lambda edge: None)
        self.connection = mysql.connector.connect(
            host=host, port=int(port), user=user, password=password, database=database,
            connection_timeout=5, autocommit=True,
        )
        self.db = _Connection(self.connection)
        try:
            row = self.db.execute("SELECT key_check FROM configuration").fetchone()
            if row is None or not hmac.compare_digest(row["key_check"], self.sign(b"key-check")):
                raise ValueError("incorrect or uninitialized repository integrity key")
        except BaseException:
            self.close()
            raise

    def close(self):
        self.connection.close()

    def tx(self):
        return _Transaction(self.connection)

    def load(self, key):
        row = self.db.execute("SELECT * FROM race WHERE `key`=? FOR UPDATE", (key,)).fetchone()
        if row is None:
            return None
        if row["quarantined"]:
            return {"status": "quarantined"}
        try:
            if not hmac.compare_digest(row["mac"], self.sign(row["payload"])):
                raise ValueError("record digest mismatch")
            record = decode(row["payload"])
            race = record["race"]
            expected = (key, row["version"], row["number"], row["ends"], row["status"],
                        row["revision"], 1)
            actual = (race["key"], race["scheduleVersion"], race["raceNo"], race["endsAt"],
                      record["status"], record["revision"], record["recordVersion"])
            if expected != actual or race["key"] != f'{race["scheduleVersion"]}/{race["raceNo"]}':
                raise ValueError("record format, revision, or index mismatch")
            return record
        except (ValueError, TypeError, KeyError):
            self.db.execute("UPDATE race SET quarantined=1 WHERE `key`=?", (key,)).rowcount
            return {"status": "quarantined"}

    def write(self, record, create=False):
        race = record["race"]
        if create:
            record["revision"] = 1
            data = self.encode_record(record)
            self.db.execute(
                "INSERT INTO race(`key`,version,number,ends,status,revision,payload,mac) "
                "VALUES(?,?,?,?,?,?,?,?)",
                (race["key"], race["scheduleVersion"], race["raceNo"], race["endsAt"],
                 record["status"], 1, data, self.sign(data)),
            ).rowcount
            return

        row = self.db.execute("SELECT revision FROM race WHERE `key`=? FOR UPDATE",
                              (race["key"],)).fetchone()
        if row is None:
            raise ValueError("cannot update a missing race")
        record["revision"] = row["revision"] + 1
        data = self.encode_record(record)
        self.db.execute(
            "UPDATE race SET status=?,revision=?,payload=?,mac=? WHERE `key`=?",
            (record["status"], record["revision"], data, self.sign(data), race["key"]),
        ).rowcount

    @staticmethod
    def encode_record(record):
        from repository import encode
        return encode(record)

    def publish(self, draft):
        key = draft["race"]["key"]
        with self.tx():
            existing = self.load(key)
            if existing is not None:
                if existing["status"] == "quarantined":
                    return existing, False
                if any(existing.get(name) != draft.get(name) for name in INPUTS):
                    raise ValueError("race identity already has different published inputs")
                return existing, False
            check_publication(draft)
            record = {name: draft[name] for name in INPUTS}
            record.update(recordVersion=1, status="posted", postedAt=draft["postedAt"])
            self.write(record, create=True)
            self.fault("publish_before_commit")
        self.fault("publish_after_commit")
        return record, True

    def due(self, version, before):
        rows = self.db.execute(
            "SELECT `key` FROM race WHERE quarantined=0 "
            "AND status IN ('posted','started','result_generated') "
            "AND version=? AND ends<=? ORDER BY ends,number LIMIT ?",
            (version, before, RECOVERY_LIMIT),
        ).fetchall()
        return [record["race"] for row in rows
                if (record := self.load(row["key"])) is not None and "race" in record]

    def observe(self, version, now):
        with self.tx():
            row = self.db.execute("SELECT observed,acknowledged FROM clock "
                                  "WHERE version=? FOR UPDATE", (version,)).fetchone()
            if row is None:
                self.db.execute("INSERT INTO clock(version,observed,acknowledged) VALUES(?,?,NULL)",
                                (version, now)).rowcount
                return True
            if now < row["observed"] or (
                row["acknowledged"] is not None and now <= row["acknowledged"]
            ):
                return False
            self.db.execute("UPDATE clock SET observed=? WHERE version=?", (now, version)).rowcount
            return True

    def checkpoint(self, version, now):
        self.db.execute("UPDATE clock SET acknowledged=? "
                        "WHERE version=? AND observed=?", (now, version, now)).rowcount


class _Transaction:
    def __init__(self, connection):
        self.connection = connection

    def __enter__(self):
        self.connection.start_transaction(isolation_level="READ COMMITTED")
        return self

    def __exit__(self, kind, value, traceback):
        if kind is None:
            self.connection.commit()
        else:
            self.connection.rollback()
        return False
