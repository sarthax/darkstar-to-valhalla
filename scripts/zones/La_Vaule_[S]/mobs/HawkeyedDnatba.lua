-----------------------------------
-- Area: La Vaule [S]
--   NM: Hawkeyed Dnatbat (spawn HawkeyedDnatba)
-- Ported from LSB ee1f794 (job_special mixin → JobSpecialMix)
-----------------------------------
require("scripts/globals/status");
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
