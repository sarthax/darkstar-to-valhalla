"""Offline SQLite repository. The Lua scheduler remains the source of race inputs."""
from contextlib import contextmanager
import hashlib
import hmac
import json
import re
import secrets
import sqlite3

from lupa.luajit21 import lua_type


SCHEMA = """
CREATE TABLE race (
    key TEXT PRIMARY KEY, version TEXT NOT NULL, number INTEGER NOT NULL,
    status TEXT NOT NULL, ends INTEGER NOT NULL, payload BLOB NOT NULL, mac BLOB NOT NULL,
    quarantined INTEGER NOT NULL DEFAULT 0,
    UNIQUE(version, number)
);
CREATE INDEX race_due ON race(version, ends, number)
    WHERE quarantined = 0 AND status IN ('posted', 'started', 'result_generated');
CREATE TABLE clock (version TEXT PRIMARY KEY, observed INTEGER NOT NULL, acknowledged INTEGER);
CREATE TABLE configuration (key_check BLOB NOT NULL);
PRAGMA user_version = 1;
"""
LEASE_SECONDS = 5
RECOVERY_LIMIT = 16
ACTIVE = "quarantined = 0 AND status IN ('posted', 'started', 'result_generated')"
INPUTS = ("race", "field", "fieldSeed", "simulatorSeed", "simulatorVersion")


def from_lua(value):
    if lua_type(value) == "table":
        return {key: from_lua(item) for key, item in value.items()}
    return value


def to_lua(lua, value):
    if isinstance(value, dict):
        return lua.table_from({key: to_lua(lua, item) for key, item in value.items()})
    if isinstance(value, list):
        return lua.table_from([to_lua(lua, item) for item in value])
    return value


def encode(record):
    # Distinguish numeric Lua indices from strings; JSON arrays alone cannot
    # represent absent Lua keys or the mixed shape of simulator records.
    def tag(value):
        if isinstance(value, dict):
            return {
                ("s" + key if isinstance(key, str) else "i" + str(key)): tag(item)
                for key, item in value.items()
            }
        return value

    return json.dumps(tag(record), sort_keys=True, allow_nan=False, separators=(",", ":")).encode()


def decode(payload):
    def untag(pairs):
        return {key[1:] if key.startswith("s") else int(key[1:]): value for key, value in pairs}

    return json.loads(payload, object_pairs_hook=untag)


class Repository:
    def __init__(self, path, integrity_key, fault=None):
        if len(integrity_key) < 32:
            raise ValueError("use at least 32 bytes of external integrity key material")
        self.key = integrity_key
        self.fault = fault or (lambda edge: None)
        self.db = sqlite3.connect(path, isolation_level=None, timeout=5)
        self.db.row_factory = sqlite3.Row
        try:
            version = self.db.execute("PRAGMA user_version").fetchone()[0]
            if version == 0 and not self.db.execute("SELECT 1 FROM sqlite_schema LIMIT 1").fetchone():
                with self.tx():
                    # Recheck after acquiring the writer lock in case a peer initialized it.
                    if self.db.execute("PRAGMA user_version").fetchone()[0] == 0:
                        for statement in SCHEMA.strip().split(";"):
                            if statement.strip():
                                self.db.execute(statement)
                        self.db.execute("INSERT INTO configuration VALUES (?)", (self.sign(b"key-check"),))
                version = self.db.execute("PRAGMA user_version").fetchone()[0]
            if version != 1:
                raise ValueError("incompatible offline repository schema")
            verifier = self.db.execute("SELECT key_check FROM configuration").fetchone()[0]
            if not hmac.compare_digest(verifier, self.sign(b"key-check")):
                raise ValueError("incorrect repository integrity key")
            if self.db.execute("PRAGMA journal_mode=WAL").fetchone()[0] != "wal":
                raise ValueError("offline repository requires SQLite WAL")
            self.db.execute("PRAGMA synchronous=FULL")
        except BaseException:
            self.close()
            raise

    def close(self):
        self.db.close()

    def sign(self, payload):
        return hmac.digest(self.key, b"offline-circuit-record-v1\0" + payload, hashlib.sha256)

    @contextmanager
    def tx(self):
        self.db.execute("BEGIN IMMEDIATE")
        try:
            yield
            self.db.commit()
        except BaseException:
            self.db.rollback()
            raise

    def load(self, key):
        row = self.db.execute("SELECT * FROM race WHERE key=?", (key,)).fetchone()
        if row is None:
            return None
        if row["quarantined"]:
            return {"status": "quarantined"}
        try:
            if not hmac.compare_digest(row["mac"], self.sign(row["payload"])):
                raise ValueError("record digest mismatch")
            record = decode(row["payload"])
            race = record["race"]
            expected = (key, row["version"], row["number"], row["ends"], row["status"], 1)
            actual = (race["key"], race["scheduleVersion"], race["raceNo"], race["endsAt"],
                      record["status"], record["recordVersion"])
            if expected != actual or race["key"] != f'{race["scheduleVersion"]}/{race["raceNo"]}':
                raise ValueError("record format or index mismatch")
            return record
        except (ValueError, TypeError, KeyError):
            self.db.execute("UPDATE race SET quarantined=1 WHERE key=? AND mac=?", (key, row["mac"]))
            return {"status": "quarantined"}

    def write(self, record, create=False):
        race = record["race"]
        data = encode(record)
        values = (record["status"], data, self.sign(data))
        if create:
            self.db.execute(
                "INSERT INTO race(key,version,number,ends,status,payload,mac) VALUES (?,?,?,?,?,?,?)",
                (race["key"], race["scheduleVersion"], race["raceNo"], race["endsAt"], *values),
            )
        else:
            self.db.execute("UPDATE race SET status=?,payload=?,mac=? WHERE key=?", (*values, race["key"]))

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

    def claim(self, key, simulator_version, now, retry=False):
        with self.tx():
            record = self.load(key)
            if not record or record["status"] not in ("posted", "started"):
                return None, None
            race = record["race"]
            if not race["startsAt"] <= now < race["endsAt"] or now > race["startsAt"] + 60:
                return None, None
            if retry:
                if record["status"] != "started" or now < record["leaseUntil"]:
                    return None, None
            elif record["status"] != "posted":
                return None, None
            if record["simulatorVersion"] != simulator_version:
                record.update(status="unavailable", reason="simulator_version_mismatch")
                self.write(record)
                return record, None
            token = secrets.token_hex(16)
            record.update(status="started", claim=token, claimedAt=now, leaseUntil=now + LEASE_SECONDS)
            record.setdefault("startedAt", now)
            self.write(record)
            self.fault("claim_before_commit")
        self.fault("claim_after_commit")
        return record, token

    def commit(self, key, token, result, now):
        with self.tx():
            record = self.load(key)
            if (not record or record["status"] != "started" or record["claim"] != token
                    or not record["claimedAt"] <= now < min(record["leaseUntil"], record["race"]["endsAt"])):
                return False
            if result is None:
                record.update(status="unavailable", reason="simulation_failed")
            else:
                check_result(record, result)
                record.update(status="result_generated", result=result, resultCommittedAt=now)
            self.write(record)
            self.fault("result_before_commit")
        self.fault("result_after_commit")
        return True

    def finish(self, race, now):
        if now < race["endsAt"]:
            return None
        with self.tx():
            record = self.load(race["key"])
            if record and record.get("race") != race:
                if record["status"] == "quarantined":
                    return None
                raise ValueError("completion does not match the stored timetable")
            if record is None:
                record = {"race": race, "recordVersion": 1, "status": "missed"}
                self.write(record, create=True)
            elif record["status"] == "result_generated":
                record.update(status="completed", completedAt=now)
                self.write(record)
            elif record["status"] in ("posted", "started"):
                if record["status"] == "started":
                    record.update(status="unavailable", reason="execution_window_expired")
                else:
                    record["status"] = "missed"
                self.write(record)
            else:
                return None
            self.fault("completion_before_commit")
        self.fault("completion_after_commit")
        return record["status"]

    def due(self, version, before):
        rows = self.db.execute(
            f"SELECT key FROM race WHERE {ACTIVE} AND version=? AND ends<=? ORDER BY ends,number LIMIT ?",
            (version, before, RECOVERY_LIMIT),
        ).fetchall()
        records = (self.load(row["key"]) for row in rows)
        return [record["race"] for record in records if record and "race" in record]

    def watermark(self, version):
        row = self.db.execute("SELECT acknowledged FROM clock WHERE version=?", (version,)).fetchone()
        return row[0] if row else None

    def observe(self, version, now):
        return bool(self.db.execute(
            "INSERT INTO clock VALUES(?,?,NULL) ON CONFLICT(version) DO UPDATE SET observed=excluded.observed "
            "WHERE excluded.observed >= clock.observed "
            "AND (clock.acknowledged IS NULL OR excluded.observed > clock.acknowledged)",
            (version, now),
        ).rowcount)

    def checkpoint(self, version, now):
        self.db.execute("UPDATE clock SET acknowledged=? WHERE version=? AND observed=?", (now, version, now))

    def lua_adapter(self, lua):
        def wrap(method):
            def call(*args):
                result = method(*(from_lua(arg) for arg in args))
                if isinstance(result, tuple):
                    return tuple(to_lua(lua, item) for item in result)
                return to_lua(lua, result)
            return call

        return lua.table_from({
            name: wrap(getattr(self, name))
            for name in ("load", "publish", "claim", "commit", "finish", "due", "watermark", "observe", "checkpoint")
        })


def check_result(record, result):
    field = record["field"]
    racers = {
        lane: {key: field["chocobos"][lane][key]
               for key in ("stats", "orders", "item", "ability1", "ability2", "weather")}
        for lane in range(1, 9)
    }
    order, places = result["finishOrder"], result["places"]
    if (result["seed"] != record["simulatorSeed"] or result["weather"] != field["weather"]
            or result["raceId"] != record["race"]["raceNo"] % 2**32 or result["chocobos"] != racers
            or set(order) != set(range(1, 9)) or set(order.values()) != set(range(1, 9))
            or places != {lane: rank - 1 for rank, lane in order.items()}
            or set(result["sections"]) != set(range(1, 33))):
        raise ValueError("simulator output does not match claimed race inputs")
    previous = dict.fromkeys(range(1, 9), 8)
    for index in range(1, 33):
        section = result["sections"][index]
        positions = section["to"]
        if (section["from"] != previous or set(positions) != set(previous)
                or any(type(value) is not int or not 0 <= value <= 15 for value in positions.values())):
            raise ValueError("invalid simulator section positions")
        previous = positions


def check_publication(draft):
    race = draft["race"]
    race_no = race["raceNo"]
    if (type(race_no) is not int or race["key"] != f'{race["scheduleVersion"]}/{race_no}'
            or race["displayNo"] != race_no % 0x40000 or race["color"] != race_no % 4
            or not race["bettingOpensAt"] < race["bettingClosesAt"] < race["startsAt"] < race["endsAt"]
            or not race["bettingOpensAt"] <= draft["postedAt"] < race["endsAt"]
            or not re.fullmatch(r"[0-9a-f]{40}", draft["simulatorVersion"])):
        raise ValueError("invalid published race metadata")
    for seed in (draft["fieldSeed"], draft["simulatorSeed"]):
        if type(seed) is not int or not 1 <= seed <= 2147483646:
            raise ValueError("invalid race seed")
    field = draft["field"]
    birds = field["chocobos"]
    if field["weather"] not in (1, 6) or set(birds) != set(range(1, 9)):
        raise ValueError("invalid published field")
    names = {bird["name"] for bird in birds.values()}
    if len(names) != 8 or any(not isinstance(name, str) or not name for name in names):
        raise ValueError("invalid published racer names")
