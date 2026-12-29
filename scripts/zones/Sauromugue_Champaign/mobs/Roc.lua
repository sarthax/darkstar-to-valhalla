-----------------------------------
-- Area: Sauromugue Champaign
--  HNM: Roc
-- Ported from LSB ee1f794; title + despawn retained
-- Pool 3376 also in sql/slices/nyzul-investigation — NO cmbDmgMult SQL change (leave 125)
-- Skipped: rage mixin, addImmunity Lua, xi.hunts
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/titles");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 20000);
    mob:setMobMod(MOBMOD_GIL_MAX, 20000);
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMod(MOD_EVA, 400);
    mob:setMod(MOD_ATT, 325);
    mob:setMod(MOD_ACC, 525);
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
    player:addTitle(ROC_STAR);
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    UpdateNMSpawnPoint(mob:getID());
    mob:setRespawnTime(math.random(75600, 86400));
end;
