-----------------------------------
-- Area: Vunkerl Inlet [S]
--   NM: Pallas
-- Ported from LSB ee1f794: SPECIAL_SKILL 0; tiger pet via sql/mob_pets.sql
--   row (17117250, offset 1). Pet IDs: 17117251-17117253 (Pallas_s_Tiger).
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

local PALLAS_ID = 17117250;
local PET_IDS = { 17117251, 17117252, 17117253 };

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_SPECIAL_SKILL, 0); -- do not use call_beast
    JobSpecialMix.onSpawn(mob);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    JobSpecialMix.onEngage(mob);
    -- Attach first tiger via mob_pets / spawnPet when available
    if (mob:getPet() == nil) then
        mob:spawnPet();
    end
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    JobSpecialMix.onFight(mob, target);

    if (os.time() < mob:getLocalVar("petTimer")) then
        return;
    end

    -- Resummon a dead tiger every 60s (LSB callPets maxSpawns=1 cadence)
    for _, petId in ipairs(PET_IDS) do
        local pet = GetMobByID(petId);
        if (pet ~= nil and pet:isDead()) then
            local spawned = SpawnMob(petId);
            if (spawned ~= nil) then
                spawned:updateEnmity(target);
            end
            mob:setLocalVar("petTimer", os.time() + 60);
            break;
        end
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    for _, petId in ipairs(PET_IDS) do
        DespawnMob(petId);
    end
end;
