-----------------------------------
-- Area: Horlais Peak
--   NM: Helltail Harry
-- Ported from LSB ee1f794 (BCNM: Tails of Woe)
-- Skipped: addImmunity Lua, RES_RANK, spell-choose, xi.hunts
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_MAGIC_COOL, 60);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
