"""Run SQLite qualification using throwaway, worktree-local databases."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import os
import subprocess
import sys
from tempfile import TemporaryDirectory
from threading import Barrier
from time import perf_counter

from lupa.luajit21 import LuaRuntime

sys.dont_write_bytecode = True
from repository import LEASE_SECONDS, RECOVERY_LIMIT, Repository, encode, from_lua, to_lua

HERE = Path(__file__).resolve().parent
KEY = b"offline qualification key, not a production secret"
VERSION = "97037d1edcf4c4c2474442ed843bcdafa8bae83c"
EPOCH = 1848287 * 900
CRASH_EXIT = 73


class Session:
    opened = set()

    def __init__(self, path, period=900, crash=None, report_invocations=False):
        self.simulations = 0
        self.commitments = 0
        self.now = None

        def terminate(edge):
            if edge == crash:
                os._exit(CRASH_EXIT)

        def invoked():
            self.simulations += 1
            if report_invocations:
                print("physical invocation", flush=True)

        def fault(edge):
            if edge == "result_after_commit":
                self.commitments += 1
                if report_invocations:
                    print("result transaction committed", flush=True)
            terminate(edge)

        self.repository = Repository(path, KEY, fault)
        self.opened.add(self)
        self.lua = LuaRuntime(unpack_returned_tuples=True)
        lua = self.lua
        lua.globals().tool_dir = HERE.parent.as_posix() + "/"
        lua.globals().count_invocation = invoked
        lua.globals().simulation_fault = lambda: terminate("during_simulation")
        lua.globals().interrupt_simulation = crash == "during_simulation"
        self.schedule = lua.globals().dofile((HERE.parent / "schedule.lua").as_posix()).new(
            lua.table_from({"period": period})
        )
        lifecycle = lua.globals().dofile((HERE.parent / "lifecycle.lua").as_posix())
        self.simulate = lua.eval("dofile(tool_dir .. '../sim.lua').run")
        simulate = lua.eval("""function(run)
            return function(input)
                count_invocation()
                if interrupt_simulation then
                    -- Pinned simulator.lua: enter the running portion after
                    -- the opening section, before any result is returned.
                    debug.sethook(function(_, line)
                        if line == 569 and debug.getinfo(2, 'S').source:match('upstream/simulator%.lua$') then
                            simulation_fault()
                        end
                    end, 'l')
                end
                local result = run(input)
                debug.sethook()
                return result
            end
        end""")(self.simulate)
        self.engine = lifecycle.new(lua.table_from({
            "schedule": self.schedule, "clock": lua.eval("function(read) return function() return read() end end")(
                lambda: self.now
            ),
            "repository": self.repository.lua_adapter(lua),
            "fieldSeed": 7531, "simulatorSeed": 23197, "simulate": simulate,
        }))

    def close(self):
        self.repository.close()
        self.opened.discard(self)

    def race(self, number=0):
        return from_lua(self.schedule.race(number))

    def tick(self, timestamp):
        self.now = timestamp
        return list(self.engine.tick().values())

    def status(self, number=0):
        return self.engine.getRace(number).status

    def result(self, number=0):
        return from_lua(self.engine.getResult(number))

    def run_record(self, record):
        return from_lua(self.simulate(to_lua(self.lua, {
            "raceId": record["race"]["raceNo"] % 2**32,
            "seed": record["simulatorSeed"], "weather": record["field"]["weather"],
            "chocobos": record["field"]["chocobos"],
        })))


def killed(path, timestamp, edge):
    child = subprocess.run(
        [sys.executable, "-B", __file__, "child", str(path), str(timestamp), edge],
        capture_output=True, text=True, timeout=30,
    )
    assert child.returncode == CRASH_EXIT, (edge, child.returncode, child.stdout, child.stderr)
    return child.stdout.count("physical invocation"), child.stdout.count("result transaction committed")


def crash_matrix(directory):
    cases = (
        ("publish_before_commit", "bettingOpensAt", "unposted", 0),
        ("publish_after_commit", "bettingOpensAt", "posted", 0),
        ("claim_before_commit", "startsAt", "posted", 0),
        ("claim_after_commit", "startsAt", "started", 0),
        ("during_simulation", "startsAt", "started", 1),
        ("result_before_commit", "startsAt", "started", 1),
        ("result_after_commit", "startsAt", "result_generated", 1),
        ("completion_before_commit", "endsAt", "result_generated", 0),
        ("completion_after_commit", "endsAt", "completed", 0),
    )
    for edge, boundary, expected, physical in cases:
        path = directory / f"{edge}.sqlite"
        session = Session(path)
        race = session.race()
        original = None
        before = 0
        if boundary != "bettingOpensAt":
            session.tick(race["bettingOpensAt"])
            original = session.repository.load(race["key"])["field"]
        if boundary == "endsAt":
            session.tick(race["startsAt"])
            before = session.simulations
        session.close()
        assert killed(path, race[boundary], edge) == (physical, int(edge == "result_after_commit"))

        session = Session(path)
        assert session.status() == expected and session.tick(race[boundary] - 1) == []
        assert (session.result() is not None) == (expected == "completed")
        if boundary == "bettingOpensAt":
            session.tick(race[boundary])
            assert session.status() == "posted"
            original = session.repository.load(race["key"])["field"]
        if boundary != "endsAt":
            resume = race["startsAt"] + (LEASE_SECONDS if expected == "started" else 0)
            session.tick(resume)
            assert session.status() == "result_generated" and session.result() is None
        session.tick(race["endsAt"])
        assert session.status() == "completed"
        record = session.repository.load(race["key"])
        assert record["field"] == original and session.result() == session.run_record(record)
        assert before + physical + session.simulations == (2 if edge in ("during_simulation", "result_before_commit") else 1)
        session.close()
        print(f"PASS killed {edge}: recovered {expected} -> completed")


def conflicts(directory):
    path = directory / "claims.sqlite"
    session = Session(path)
    race = session.race()
    key = race["key"]
    start = race["startsAt"]
    session.tick(race["bettingOpensAt"])
    record = session.repository.load(key)
    assert session.repository.publish(record)[1] is False
    modified = {**record, "fieldSeed": 13}
    try:
        session.repository.publish(modified)
    except ValueError:
        pass
    else:
        raise AssertionError("conflicting field accepted")
    assert session.repository.claim(key, VERSION, start - 1) == (None, None)
    barrier = Barrier(2)

    def compete():
        repo = Repository(path, KEY)
        try:
            barrier.wait(timeout=10)
            return repo.claim(key, VERSION, start)[1]
        finally:
            repo.close()

    with ThreadPoolExecutor(max_workers=2) as pool:
        tokens = [future.result() for future in [pool.submit(compete), pool.submit(compete)]]
    assert bool(tokens[0]) != bool(tokens[1])
    first = next(token for token in tokens if token)
    assert session.repository.claim(key, VERSION, start + LEASE_SECONDS - 1, True) == (None, None)
    _, replacement = session.repository.claim(key, VERSION, start + LEASE_SECONDS, True)
    result = session.run_record(record)
    assert first != replacement
    assert not session.repository.commit(key, first, result, start + LEASE_SECONDS)
    assert session.repository.commit(key, replacement, result, start + LEASE_SECONDS)
    assert not session.repository.commit(key, replacement, result, start + LEASE_SECONDS)
    assert not session.repository.finish(race, race["endsAt"] - 1) and session.result() is None
    try:
        session.repository.finish({**race, "endsAt": race["endsAt"] - 1}, race["endsAt"] - 1)
    except ValueError:
        pass
    else:
        raise AssertionError("forged completion boundary accepted")
    session.tick(race["endsAt"])
    assert session.result() == result
    session.close()
    print("PASS concurrent writers, expired/stale fences, immutable field and single result")


def identities_and_integrity(directory):
    path = directory / "identity.sqlite"
    session = Session(path)
    baseline = session.race()
    for number in (0, 0x40000):
        race = session.race(number)
        session.tick(race["startsAt"])
        session.tick(race["endsAt"])
        assert session.result(number)
    wrapped = session.race(0x40000)
    assert baseline["displayId"] == wrapped["displayId"] and baseline["key"] != wrapped["key"]
    session.close()

    changed = Session(path, period=600)
    race = changed.race()
    assert race["key"] != baseline["key"] and changed.status() == "unposted"
    changed.tick(race["startsAt"])
    changed.tick(race["endsAt"])
    assert changed.result() and changed.repository.load(baseline["key"])["status"] == "completed"
    changed.repository.db.execute("UPDATE race SET payload=? WHERE key=?", (b"{}", race["key"]))
    assert changed.result() is None and changed.status() == "quarantined"
    incompatible = changed.repository.load(wrapped["key"])
    payload = encode({**incompatible, "recordVersion": 2})
    changed.repository.db.execute("UPDATE race SET payload=?,mac=? WHERE key=?",
                                  (payload, changed.repository.sign(payload), wrapped["key"]))
    assert changed.repository.load(wrapped["key"]) == {"status": "quarantined"}
    changed.close()
    try:
        Repository(path, b"x" * 32)
    except ValueError:
        pass
    else:
        raise AssertionError("invalid integrity key accepted")

    session = Session(directory / "mismatch.sqlite")
    race = session.race()
    session.tick(race["bettingOpensAt"] - 900)
    draft = session.repository.load(session.race(-1)["key"])
    session.repository.publish({**draft, "race": race, "postedAt": race["bettingOpensAt"], "simulatorVersion": "f" * 40})
    session.tick(race["startsAt"])
    assert session.status() == "unavailable" and session.simulations == 0 and session.result() is None
    session.close()
    print("PASS display wrap, schedule changes, tampered and incompatible rows, wrong key and unavailable simulator")


def bounded_recovery(directory):
    session = Session(directory / "bounded.sqlite")
    race = session.race()
    session.tick(race["bettingOpensAt"])
    original = session.repository.load(race["key"])
    for number in range(1, 41):
        scheduled = session.race(number)
        session.repository.publish({**original, "race": scheduled, "postedAt": scheduled["bettingOpensAt"]})
    _, token = session.repository.claim(race["key"], VERSION, race["startsAt"])
    assert token
    session.tick(race["startsAt"] + 61)
    assert session.status() == "interrupted"
    later = session.race(100000)
    events = session.tick(later["slotStartsAt"])
    assert sum(event.kind in ("race_unavailable", "race_missed") for event in events) <= RECOVERY_LIMIT
    assert session.status() == "unavailable" and session.result() is None
    assert session.tick(race["startsAt"]) == [] and session.simulations == 0
    assert session.status(5000) == "missed" and not session.repository.load(session.race(5000)["key"])
    original_version = race["scheduleVersion"]
    assert session.repository.due(original_version, later["slotStartsAt"])
    for delta in (1, 2, 3):
        session.tick(later["slotStartsAt"] + delta)
    assert not session.repository.due(original_version, later["slotStartsAt"])
    session.close()
    print("PASS bounded indexed reconciliation, unavailable interruption and no historical catch-up")


def quiet_cursor(directory):
    path = directory / "quiet-cursor.sqlite"
    session = Session(path)
    race = session.race()
    start = race["startsAt"]
    session.tick(start)
    for now in range(start + 1, start + 30):
        assert not session.tick(now)
    assert session.repository.watermark(race["scheduleVersion"]) == start
    session.close()

    session = Session(path)
    assert not session.tick(start + 10)  # Re-observe quiet time with no new effect.
    assert not session.tick(start + 9)
    assert session.status() == "result_generated" and session.result() is None and session.simulations == 0
    session.tick(race["endsAt"])
    assert session.result() and session.simulations == 0
    session.close()
    print("PASS restart inside elided quiet ticks neither replays decisions nor exposes results")


def campaign(path, interrupted):
    started = perf_counter()
    session = Session(path)
    counts = {}
    snapshots = {}
    physical = 0
    commitments = 0
    faults = {}
    if interrupted:
        faults = {
            EPOCH + 8 * 900 + 47: "publish_after_commit",
            EPOCH + 17 * 900 + 359: "claim_after_commit",
            EPOCH + 34 * 900 + 359: "during_simulation",
            EPOCH + 51 * 900 + 359: "result_before_commit",
            EPOCH + 68 * 900 + 359: "result_after_commit",
            EPOCH + 85 * 900 + 555: "completion_before_commit",
        }
    for timestamp in range(EPOCH, EPOCH + 86400):
        if timestamp in faults:
            physical += session.simulations
            commitments += session.commitments
            session.close()
            invocations, committed = killed(path, timestamp, faults[timestamp])
            physical += invocations
            commitments += committed
            session = Session(path)
        for event in session.tick(timestamp):
            counts[event.kind] = counts.get(event.kind, 0) + 1
            if event.kind == "field_posted":
                snapshots[event.raceNo] = from_lua(session.engine.getRace(event.raceNo).field)
            if event.kind in ("race_started", "result_generated"):
                assert session.result(event.raceNo) is None
            if event.kind == "race_completed":
                assert session.result(event.raceNo) is not None

    fields = {}
    digest = 0
    for number in range(98):
        race = session.race(number)
        record = session.repository.load(race["key"])
        fields[number] = record["field"]
        assert len({bird["name"] for bird in fields[number]["chocobos"].values()}) == 8
        assert fields[number] == snapshots.get(number, fields[number])
        if number >= 96:
            assert record["status"] == "posted" and session.result(number) is None
            continue
        result = session.result(number)
        assert record["status"] == "completed" and record["result"] == result
        assert race["startsAt"] <= record["resultCommittedAt"] < race["endsAt"] <= record["completedAt"]
        for rank in range(1, 9):
            lane = result["finishOrder"][rank]
            assert result["places"][lane] == rank - 1
            digest = (digest * 31 + lane) % 2147483647
        for index in range(1, 33):
            for lane in range(1, 9):
                position = result["sections"][index]["to"][lane]
                assert 0 <= position <= 15
                digest = (digest * 31 + position) % 2147483647
    logical, completed, unavailable = session.repository.db.execute(
        "SELECT SUM(status IN ('result_generated','completed')), SUM(status='completed'), "
        "SUM(quarantined=1 OR status='unavailable') FROM race"
    ).fetchone()
    physical += session.simulations
    commitments += session.commitments
    session.repository.db.execute("PRAGMA wal_checkpoint(TRUNCATE)")
    session.close()
    assert completed == logical == commitments == 96 and unavailable == 0 and digest == 674030142
    assert physical == (98 if interrupted else 96)
    if not interrupted:
        assert sum(counts.values()) == 866 and counts["field_posted"] == 98
    else:
        assert counts["race_completed"] == 96
    print(f"CAMPAIGN {'restarts' if interrupted else 'normal'} ticks=86400 completed={completed} "
          f"logical={logical} physical={physical} events={sum(counts.values())} "
          f"public=96 unavailable_or_quarantined={unavailable} digest={digest} "
          f"interruptions={len(faults)} bytes={path.stat().st_size} seconds={perf_counter() - started:.3f}")
    return fields


def main():
    with TemporaryDirectory(prefix=".qualification-", dir=HERE) as name:
        directory = Path(name)
        try:
            crash_matrix(directory)
            conflicts(directory)
            identities_and_integrity(directory)
            bounded_recovery(directory)
            quiet_cursor(directory)
            if "--faults-only" not in sys.argv:
                assert campaign(directory / "baseline.sqlite", False) == campaign(directory / "restarts.sqlite", True)
                print("PASS all 98 published field snapshots match across campaigns")
        finally:
            for session in tuple(Session.opened):
                session.close()


if __name__ == "__main__":
    if sys.argv[1:2] == ["child"]:
        session = Session(Path(sys.argv[2]), crash=sys.argv[4], report_invocations=True)
        session.tick(int(sys.argv[3]))
        raise AssertionError(f"fault did not fire: {sys.argv[4]}")
    else:
        main()
