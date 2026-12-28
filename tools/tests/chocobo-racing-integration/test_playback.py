"""Spectator frames against the offline writer, byte for byte.  py -3.11 -B tools/tests/chocobo-racing-integration/test_playback.py"""
import sys
from pathlib import Path

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "chocobo-racing-packet-prep"))

from lupa.luajit21 import LuaRuntime  # noqa: E402

from serialize import serialize  # noqa: E402

lua = LuaRuntime(unpack_returned_tuples=True, encoding="latin-1")
G = (ROOT / "scripts/globals/chocobo_racing").as_posix()
playback = lua.globals().dofile(G + "/playback.lua")
fields = lua.globals().dofile(G + "/recurring/field.lua")
sim = lua.globals().dofile(G + "/sim.lua")
schedule = lua.globals().dofile(G + "/recurring/schedule.lua").new()
ok = 0

for raceNo in (1000, 58067600, 262143, 262144):
    field = fields.generate(raceNo, 7531)
    drawn = lua.eval("function(sim, field, n) return sim.run(sim.synthetic(n % 2147483646 + 1, 8)) end")(sim, field, raceNo)
    # the real result uses the field's own birds; build the same from the field the way the repository stores it
    result = lua.eval("""function(sim, field, seed)
        local r = sim.run({ seed = seed, weather = field.weather, chocobos = (function()
            local t = {}
            for i = 1, 8 do local b = field.chocobos[i]; t[i] = { stats = b.stats, orders = b.orders, item = b.item, ability1 = b.ability1, ability2 = b.ability2, weather = b.weather } end
            return t end)(), raceId = 0 })
        return r end""")(sim, field, 23197 + raceNo % 1000)
    race = schedule.race(raceNo)
    mine = [f.encode("latin-1") for f in playback.frames(field, result, race.color).values()]
    birds = []
    for lane in range(1, 9):
        b = field.chocobos[lane]
        birds.append({"stats": {k: b.stats[k] for k in ("str", "end", "dsc", "rcp")},
                      **{k: b[k] for k in ("orders", "item", "ability1", "ability2", "weather", "temperament", "gender", "color", "size")}})
    sections = []
    for i in range(1, 33):
        s = result.sections[i]
        sec = {k: [s[k][lane] for lane in range(1, 9)] for k in ("from", "to")}
        if s.trigger is not None:
            sec["trigger"] = dict(s.trigger.items())
        sections.append(sec)
    # viewings are always shown dry (playback.lua VIEW_WEATHER); the simulation still uses field.weather
    reference = serialize({"weather": 1, "chocobos": birds, "sections": sections,
                           "places": [result.places[l] for l in range(1, 9)]}, counter=race.color)
    assert len(mine) == 6 and all(len(f) == 200 for f in mine)
    for index, (a, b) in enumerate(zip(mine, reference)):
        assert a == b, (raceNo, index, a.hex()[:80], b.hex()[:80])
    ok += 1
print("PASS %d races: six frames byte-identical to serialize.py" % ok)

# callback values
places = [7, 1, 0, 3, 5, 4, 6, 2]
assert playback.resultWord(lua.table_from(places)) == sum(p << (4 * i) for i, p in enumerate(places))
top = playback.topLane(lua.table_from(places))
assert top == 2, top  # lanes 2 (place 0) and 1 (place 1): the higher 0-based lane is 2
intro = [list(playback.intro(1000 + i, 23197).values()) for i in range(400)]
assert all(len(x) == 2 and (x[0] % 64) < 16 and x[1] % 64 < 16 for x in intro)
assert intro == [list(playback.intro(1000 + i, 23197).values()) for i in range(400)], "must be deterministic"
variant = sum(1 for x in intro if x[0] >= 64) / len(intro)
assert 0.3 < variant < 0.5, variant
steps = [((x[1] % 64) - (x[0] % 64)) % 16 for x in intro]
assert set(steps) <= {3, 4, 5} and steps.count(3) > steps.count(4) > steps.count(5), (steps.count(3), steps.count(4), steps.count(5))
print("PASS result word, top lane, deterministic intro draw near upstream distribution (variant %.2f)" % variant)
