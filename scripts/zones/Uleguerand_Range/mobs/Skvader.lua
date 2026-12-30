-----------------------------------
-- Area: Uleguerand Range
--   NM: Skvader
-- Ported from LSB ee1f794
-- Skipped: xi.hunts
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 20);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
