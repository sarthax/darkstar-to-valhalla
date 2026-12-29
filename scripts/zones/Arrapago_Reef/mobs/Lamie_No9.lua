-----------------------------------
-- Area: Arrapago Reef
--   NM: Lamie No9
-- Ported from LSB ee1f794 scripts/zones/Arrapago_Reef/mobs/Lamie_No9.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- TODO(DSP): LSB xi.pet.setMobPet / callPets — no setMobPet binding here
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    UpdateNMSpawnPoint(mob:getID());
    mob:setRespawnTime(math.random(252000, 259200)); -- LSB despawn 252000-259200s
end;
