-----------------------------------
-- Area: Uleguerand Range
--   NM: Magnotaur
-- Ported from LSB ee1f794
-- Skipped: xi.hunts
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:addMod(MOD_REGAIN, 50);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
