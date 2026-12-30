-----------------------------------
-- Area: Horlais Peak
--  Mob: Bisan
-- BCNM: Carapace Combatants
-- Ported from LSB ee1f794
-- SILENCE_MEVA/SLEEP_MEVA -> MOD_SILENCERES/MOD_SLEEPRES
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_SILENCERES, 75);
    mob:setMod(MOD_SLEEPRES, 50);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
