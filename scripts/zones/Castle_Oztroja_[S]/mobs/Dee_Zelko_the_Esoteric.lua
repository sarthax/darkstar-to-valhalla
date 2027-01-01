-----------------------------------
-- Area: Castle Oztroja [S]
--   NM: Dee_Zelko_the_Esoteric
-- Not ported: spell lists that change with HP.
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 14);
    mob:setMod(MOD_UFASTCAST, 100);
end;

function onMobEngaged(mob, target)
    JobSpecialMix.onEngage(mob);
end;

function onMobFight(mob, target)
    JobSpecialMix.onFight(mob, target);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(7200, 14400));
end;
