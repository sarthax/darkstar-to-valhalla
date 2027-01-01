-----------------------------------
-- Area: Castle Oztroja [S]
--   NM: Vee_Ladu_the_Titterer
-----------------------------------
require("scripts/mixins/job_special");

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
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
