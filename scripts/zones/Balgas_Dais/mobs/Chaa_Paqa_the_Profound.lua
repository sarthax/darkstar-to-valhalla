-----------------------------------
-- Area: Balga's Dais
--  Mob: Chaa Paqa the Profound
-- Ported from LSB ee1f794 (Saintly Invitation)
-- Skipped: xi.pet.setMobPet
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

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
