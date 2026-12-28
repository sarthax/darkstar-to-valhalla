"""Offline checks of what players are shown.  py -3.11 -B tools/tests/chocobo-racing-integration/test_circuit.py"""
from pathlib import Path

from lupa.luajit21 import LuaRuntime

ROOT = Path(__file__).resolve().parents[3]
lua = LuaRuntime(unpack_returned_tuples=True, encoding="latin-1")
lua.execute("package.path = '%s/?.lua;' .. package.path" % ROOT.as_posix())
RACING = (ROOT / "scripts/globals/chocobo_racing").as_posix()
circuit = lua.globals().dofile(RACING + "/circuit.lua")
schedules = lua.globals().dofile(RACING + "/recurring/schedule.lua")
field = lua.globals().dofile(RACING + "/recurring/field.lua")
schedule = schedules.new()
now = [schedule.race(100).startsAt + 1]
drawn = field.generate(100, 7531)
completed = set()
make = lua.eval("""function(circuit, schedule, drawn, clock, done, race_no)
    local service = {
        getRace = function(n) return { status = 'posted', field = drawn } end,
        getResult = function(n) if done(n) then return { finishOrder = { 3, 2, 1, 4, 5, 6, 7, 8 } } end end,
    }
    return circuit.new(schedule, service, clock)
end""")
api = make(circuit, schedule, drawn, lambda: now[0], lambda n: n in completed, 100)

assert len(list(api.results(5).values())) == 0, "a running race must show no result"
completed.add(99)
shown = list(api.results(5).values())
assert len(shown) == 1 and shown[0].startswith("Race %d: 1st No.3 " % schedule.race(99).displayNo), shown

for kind, size, count, packet in ((1, 68, 1, 0x73), (2, 176, 4, 0x74)):
    answer_type, payloads = api.request(2, kind)
    payloads = [p.encode("latin-1") for p in payloads.values()]
    assert answer_type == packet and len(payloads) == count and all(len(p) == size for p in payloads)
    assert all(int.from_bytes(p[:4], "little") == 2 for p in payloads)
assert api.request(4, 1) is None and api.request(-1, 2) is None and api.request(0, 3) is None

odds = circuit.oddsPayload(0, 15, 0x40005).encode("latin-1")
assert int.from_bytes(odds[4:8], "little") == (15 << 18) | 5
assert all(int.from_bytes(odds[12 + i * 2:14 + i * 2], "little") == 50000 for i in range(28))

bird = drawn.chocobos[1]
stats = circuit.listPayloads(0, 6, drawn.chocobos)[2].encode("latin-1")[16:28]
assert stats[0] == bird.orders + bird.item * 16
assert list(stats[4:8]) == [bird.stats.str, bird.stats["end"], bird.stats.dsc, bird.stats.rcp]
dna = int.from_bytes(stats[8:12], "little")
assert (dna >> 9 & 15, dna >> 13 & 15, dna >> 17 & 7, dna >> 20 & 15, dna >> 24 & 1, dna >> 25 & 7, dna >> 28 & 7) == (
    bird.ability1, bird.ability2, bird.temperament, bird.weather, bird.gender, bird.color, bird.size)
print("PASS results only when completed, packet sizes and layout, odds are always no-bet, bad requests ignored")
