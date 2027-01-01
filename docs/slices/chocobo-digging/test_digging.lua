-- Stubbed simulation, run by test_digging.py from the repo root.
SKILL_DIG = 59
DIG_FATIGUE = 1
utils = { clamp = function(v, lo, hi) return math.max(lo, math.min(hi, v)) end }
package.loaded["scripts/globals/status"] = true
package.loaded["scripts/globals/utils"] = true
package.loaded["scripts/globals/settings"] = true
package.path = "./?.lua;" .. package.path

local now, moon, day = 100000, 10, 0
os.time = function() return now end
VanadielMoonPhase = function() return moon end
VanadielDayElement = function() return day end

require("scripts/globals/chocobo_digging")

local function newPlayer(zone)
    local p = { vars = {}, locals = {}, rank = 0, x = 10, z = -500, items = {}, nothing = 0, got = 0 }
    function p:getVar(n) return self.vars[n] or 0 end
    function p:setVar(n, v) self.vars[n] = v end
    function p:getLocalVar(n) return self.locals[n] or 0 end
    function p:setLocalVar(n, v) assert(v >= 0, n) self.locals[n] = v end
    function p:getSkillRank() return self.rank end
    function p:setSkillRank(_, r) self.rank = r end
    function p:getZoneID() return zone end
    function p:getXPos() return self.x end
    function p:getZPos() return self.z end
    function p:getWeather() return 13 end
    function p:addItem(id) self.items[id] = (self.items[id] or 0) + 1 return true end
    function p:messageText() self.nothing = self.nothing + 1 end
    function p:messageSpecial() self.got = self.got + 1 end
    return p
end

local msg = { 1, 2, 3 }
local function dig(p)
    now = now + 60
    p.x = p.x + 6
    assert(chocoboDig(p, true, msg) == true)
    assert(chocoboDig(p, false, msg) == true)
end

-- cooldowns
local p = newPlayer(101)
chocoboDigZoneIn(p)
assert(chocoboDig(p, true, msg) == false, "zone delay")
now = now + 60
assert(chocoboDig(p, true, msg) == true)
chocoboDig(p, false, msg)
assert(chocoboDig(p, true, msg) == false, "dig delay")
now = now + 15
assert(chocoboDig(p, true, msg) == true)
local before = p.got
chocoboDig(p, false, msg)
assert(p.got == before, "same spot finds nothing")

-- fatigue and daily reset
p = newPlayer(101)
while p.got < 100 do dig(p) end
for _ = 1, 50 do dig(p) end
assert(p.got == 100, "fatigue limit")
now = now + 86400
for _ = 1, 20 do dig(p) end
assert(p.got > 100, "next day")

-- every zone, every day, all ranks; skill-up reaches the cap
for zone in pairs(CHOCOBO_DIG_DATA) do
    p = newPlayer(zone)
    for i = 1, 400 do
        day, moon = i % 8, i % 101
        p.vars['[DIG]DigCount'] = 0
        if i % 40 == 0 then p.vars['[DIG]Skill'] = i * 2 end
        dig(p)
    end
    assert(p.got > 0, "no finds in zone " .. zone)
end
p = newPlayer(101)
for _ = 1, 30000 do p.vars['[DIG]DigCount'] = 0 dig(p) end
assert(p.vars['[DIG]Skill'] == 1000 and p.rank == 10, "skill cap")
print("simulation ok")
