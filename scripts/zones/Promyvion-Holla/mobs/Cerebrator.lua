-----------------------------------
-- Area: Promyvion-Holla
--   NM: Cerebrator
-- Ported from LSB ee1f794
-- Skipped: families/empty_terroanima mixin (absent in DSP)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setRespawnTime(math.random(3600, 21600));
    mob:setMod(MOD_REGAIN, 100);
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(3600, 21600));
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
