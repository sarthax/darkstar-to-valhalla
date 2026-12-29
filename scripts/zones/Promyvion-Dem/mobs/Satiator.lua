-----------------------------------
-- Area: Promyvion-Dem
--   NM: Satiator
-- Ported from LSB ee1f794
-- Skipped: families/empty_terroanima mixin (absent in DSP)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setRespawnTime(3600 + math.random(600, 900));
    mob:setMod(MOD_REGAIN, 100);
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setRespawnTime(3600 + math.random(600, 900));
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
