-----------------------------------
-- Area: Beadeaux
--   NM: Bi'Gho Headtaker
-- Ported from LSB ee1f794
-- Skipped: xi.hunts; LSB filename BiGho_Headtaker -> DSP spawn name Bi_Gho_Headtaker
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
