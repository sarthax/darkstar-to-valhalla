-----------------------------------
-- Area: La_Vaule_[S]
--   NM: Hawkeyed Dnatbat
-- Ported from LSB ee1f794
-- JobSpecialMix (LSB job_special mixin); Davoi same-name owned elsewhere
-----------------------------------
require("scripts/mixins/job_special");
require("scripts/globals/status");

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
