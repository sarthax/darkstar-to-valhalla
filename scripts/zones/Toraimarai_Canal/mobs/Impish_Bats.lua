-----------------------------------
-- Area: Toraimarai Canal
--  Mob: Impish Bats
-- Ported from LSB ee1f794
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
