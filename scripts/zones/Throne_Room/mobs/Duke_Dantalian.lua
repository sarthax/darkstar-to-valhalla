-----------------------------------
-- Area: Throne Room
--   NM: Duke Dantalian
-- Ported from LSB ee1f794 (BCNM: Kindred Spirits — SMN)
-- Skipped: setMobPet / pet_resummon / ASTRAL_PET_OFFSET, RES_RANK, xi.hunts
-- JobSpecial (Astral Flow) retained via JobSpecialMix
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB: xi.pet.setMobPet + ASTRAL_PET_OFFSET — not ported
end;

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
    -- LSB despawns elemental pet id+2 — skipped without pet bind
end;
