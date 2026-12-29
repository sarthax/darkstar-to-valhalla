-----------------------------------
-- Area: Beaucedine Glacier [S]
--   NM: Gigas Flesher
-- Ported from LSB ee1f794 scripts/zones/Beaucedine_Glacier_[S]/mobs/Gigas_Flesher.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default
--   and only when the pool is not shared by differently-named mobs in other zones.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose, unsupported RES_RANK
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
