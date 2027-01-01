-----------------------------------
-- Area: Castle Oztroja [S]
--   NM: Loo_Kutto_the_Pensive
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
    -- Store TP rises as HP falls: 20 at full HP, 200 from 25% down
    local lost = math.max(0, math.min(100 - mob:getHPP(), 75));
    mob:setMod(MOD_STORETP, 20 + math.floor(lost * 2.4));
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(7200, 14400));
end;
