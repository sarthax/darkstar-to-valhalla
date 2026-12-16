"""Offline test of the crying-handkerchief mechanic.  py -3.11 tools/tests/chocobo-raising/test_handkerchief.py"""
import unittest
from pathlib import Path

try:
    from lupa.lua51 import LuaRuntime
except ImportError:
    from lupa.luajit21 import LuaRuntime

ROOT = Path(__file__).resolve().parents[3]

STUBS = r'''
package.loaded["scripts/globals/keyitems"] = true
bit = bit or {}
local function op(a, b, f) local r, p = 0, 1; while a > 0 or b > 0 do local x, y = a % 2, b % 2
    if f(x, y) then r = r + p end; a, b, p = (a - x) / 2, (b - y) / 2, p * 2 end; return r end
local function u(x) return x % 4294967296 end
bit.band = bit.band or function(a, b) return op(u(a), u(b), function(x, y) return x == 1 and y == 1 end) end
bit.bor = bit.bor or function(a, b) return op(u(a), u(b), function(x, y) return x == 1 or y == 1 end) end
bit.bnot = bit.bnot or function(a) return 4294967295 - u(a) end
bit.lshift = bit.lshift or function(a, n) return u(a * 2 ^ n) end
bit.rshift = bit.rshift or function(a, n) return math.floor(u(a) / 2 ^ n) end
CHOCOBO_RAISING = { stage = { EGG = 1, CHICK = 2, ADOLESCENT = 3, ADULT_1 = 4, ADULT_2 = 5, ADULT_3 = 6, ADULT_4 = 7 },
    daysToChick = 4, daysToAdolescent = 19, daysToAdult1 = 29, daysToAdult2 = 43, daysToAdult3 = 64, daysToAdult4 = 129,
    dayLength = 86400, location = {} }
function newPlayer()
    local p = { vars = {}, locals = {}, ki = {}, updates = {} }
    function p:getVar(n) return self.vars[n] or 0 end
    function p:setVar(n, v) self.vars[n] = v end
    function p:getLocalVar(n) return self.locals[n] or 0 end
    function p:setLocalVar(n, v) self.locals[n] = v end
    function p:hasKeyItem(k) return self.ki[k] == true end
    function p:addKeyItem(k) self.ki[k] = true end
    function p:delKeyItem(k) self.ki[k] = nil end
    function p:updateEvent(...) table.insert(self.updates, { ... }) end
    return p
end
function newState() return { stage = 2, conditions = 0, last_update_age = 1, created = 0, location = 3, locked_plan = 1,
    care_plan = 0, strength = 10, endurance = 10, discernment = 10, receptivity = 10, affection = 100, energy = 100,
    hunger = 100, personality = 0, satisfaction = 0, held_item = 0, appearance = 0, weather_preference = 0,
    first_name = "Chocobo", last_name = "Chocobo" } end
-- run days up to `age` and report what the handkerchief did
function run(state, character, age)
    local records, effects = CHOCOBO_RAISING.advance(state, age * 86400, character)
    local scenes, fx = {}, {}
    for _, r in ipairs(records) do for _, s in ipairs(r[3]) do scenes[#scenes + 1] = s end end
    for _, e in ipairs(effects) do fx[#fx + 1] = e[1] end
    return table.concat(scenes, ","), table.concat(fx, ",")
end
function crying(state) return math.floor(state.conditions / 2 ^ 11) % 2 end
'''


class Handkerchief(unittest.TestCase):
    def setUp(self):
        self.lua = LuaRuntime(unpack_returned_tuples=True)
        self.lua.execute(STUBS)
        self.lua.execute((ROOT / "scripts/globals/chocobo_raising_day.lua").read_text(encoding="utf8"))
        self.g = self.lua.globals()

    def advance(self, state, character, age):
        scenes, effects = self.g.run(state, character, age)
        return [int(s) for s in scenes.split(",") if s], effects.split(",")

    def character(self, value=0, whistle=False):
        return self.lua.table_from({"handkerchief": value, "hasWhistle": whistle})

    def test_given_on_day_seven_with_crying(self):
        state, ch = self.g.newState(), self.character()
        scenes, fx = self.advance(state, ch, 7)
        self.assertEqual(scenes.count(69), 1)
        self.assertIn("addKeyItem", fx)
        self.assertEqual(ch.handkerchief, 1)
        self.assertEqual(self.g.crying(state), 1)

    def test_not_given_to_whistle_holder_or_after_cure(self):
        for ch in (self.character(whistle=True), self.character(value=3)):
            scenes, fx = self.advance(self.g.newState(), ch, 14)
            self.assertNotIn(69, scenes)
            self.assertNotIn("addKeyItem", fx)

    def test_day_passes_then_taken_back_on_day_fifteen(self):
        state, ch = self.g.newState(), self.character()
        scenes, fx = self.advance(state, ch, 8)
        self.assertEqual(ch.handkerchief, 5)
        self.assertIn("sameZone", fx)
        scenes, fx = self.advance(state, ch, 15)
        self.assertIn(53, scenes)
        self.assertIn("delKeyItem", fx)
        self.assertEqual(ch.handkerchief, 4)

    def test_returned_plays_cured_scene_once(self):
        ch = self.character(value=2)
        state = self.g.newState()
        scenes, _ = self.advance(state, ch, 3)
        self.assertEqual((scenes.count(84), ch.handkerchief), (1, 3))

    def test_hand_in_needs_a_day_and_a_zone(self):
        cr, p, saved = self.g.CHOCOBO_RAISING, self.g.newPlayer(), self.g.newState()
        p.setVar(p, "ChocoboHandkerchief", 5)
        p.addKeyItem(p, 806)
        p.setLocalVar(p, "ChocoboHandkerchiefSameZone", 1)
        cr.handlePreMenu(p, saved)
        self.assertEqual((p.updates[1][2], p.getVar(p, "ChocoboHandkerchief")), (0, 5))
        p.setLocalVar(p, "ChocoboHandkerchiefSameZone", 0)
        cr.handlePreMenu(p, saved)
        self.assertEqual(p.updates[2][2], 3 * 256 + 54)
        self.assertEqual((p.getVar(p, "ChocoboHandkerchief"), p.hasKeyItem(p, 806)), (2, False))

    def test_leaving_chocobo(self):
        cr = self.g.CHOCOBO_RAISING
        for before, after in ((0, 0), (1, 4), (5, 4), (2, 3), (3, 3)):
            p = self.g.newPlayer()
            p.setVar(p, "ChocoboHandkerchief", before)
            cr.cancelHandkerchief(p)
            self.assertEqual(p.getVar(p, "ChocoboHandkerchief"), after, before)

    def test_cured_chick_finds_the_dirty_handkerchief(self):
        self.lua.execute("HANDKERCHIEF, DIRTY_HANDKERCHIEF = 809, 810; require = function() end")
        self.lua.execute((ROOT / "scripts/globals/chocobo_raising_whistle.lua").read_text(encoding="utf8"))
        cr = self.g.CHOCOBO_RAISING
        for state, found in ((0, 809), (4, 809), (3, 810)):
            p = self.g.newPlayer()
            p.setVar(p, "ChocoboHandkerchief", state)
            p.setVar(p, "ChocoboWhistleProg", 2)
            p.setVar(p, "ChocoboWhistleHidingWalk", 1)
            p.setLocalVar(p, "ChocoboWhistleSearchWalk", 1)
            cr.handleWhistleSearch(p, self.g.newState(), 1)
            self.assertEqual((p.updates[1][1], p.hasKeyItem(p, found)), (found, True), state)


if __name__ == "__main__":
    unittest.main()
