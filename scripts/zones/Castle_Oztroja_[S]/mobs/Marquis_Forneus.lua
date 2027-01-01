-----------------------------------
-- Area: Castle Oztroja [S]
--   NM: Marquis_Forneus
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
    mob:setRespawnTime(math.random(18000, 21600));
end;
