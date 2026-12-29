-----------------------------------
-- Area: Sauromugue Champaign
--   NM: Climbpix Highrise
-- Ported from LSB ee1f794; regime checks retained
-- SQL: pool 741 cmbDmgMult 150 (exclusive)
-- Skipped: RES_RANK, xi.hunts
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/fieldsofvalor");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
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
    checkRegime(player, mob, 97, 2);
    checkRegime(player, mob, 98, 2);
end;
