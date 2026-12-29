-----------------------------------
-- Area: Balga's Dais
--   NM: Yoo Mihi the Haze
-- Ported from LSB ee1f794
-- Immunities/RES_RANK/spell-choose: skipped (DB-only / unsupported)
-- Skipped: xi.hunts
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_MAGIC_COOL, 20);
    mob:setMobMod(MOBMOD_NO_STANDBACK, 1);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    JobSpecialMix.onEngage(mob);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    JobSpecialMix.onFight(mob, target);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
