-----------------------------------
-- Area: Cloister of Frost
--  Mob: Dryad
-- Quest: Class Reunion
-- Ported from LSB ee1f794
-- Skipped: setRoamFlags / DONT_ROAM_HOME (no DSP equivalents used here)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_SOUND_RANGE, 15);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_ROAM_DISTANCE, 5);
    mob:setMobMod(MOBMOD_ROAM_COOL, 5);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
