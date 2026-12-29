-----------------------------------
-- Area: Upper Delkfutts Tower
--   NM: Enkelados
-- Ported from LSB ee1f794 scripts/zones/Upper_Delkfutts_Tower/mobs/Enkelados.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default
--   and only when the pool is not shared by differently-named mobs in other zones.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose, unsupported RES_RANK
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: SILENCE, DARK_SLEEP, LIGHT_SLEEP, TERROR
    -- No DSP IMMUNITY bit for: TERROR
    -- Desired immunity mask 17 (SQL only if pool safe + currently 0)
    -- TODO(DSP): LSB xi.pet.setMobPet / callPets — no setMobPet binding here
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
