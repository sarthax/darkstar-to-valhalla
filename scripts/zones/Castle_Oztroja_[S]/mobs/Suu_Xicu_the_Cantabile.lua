-----------------------------------
-- Area: Castle Oztroja [S]
--   NM: Suu_Xicu_the_Cantabile
-- Not ported: the pets called at 50% and 25% HP.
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
    mob:setRespawnTime(math.random(14400, 18000));
end;
