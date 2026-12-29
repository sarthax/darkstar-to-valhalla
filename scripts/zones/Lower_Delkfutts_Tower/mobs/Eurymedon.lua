-----------------------------------
-- Area: Lower Delkfutts Tower
--   NM: Eurymedon
-- Ported from LSB ee1f794 scripts/zones/Lower_Delkfutts_Tower/mobs/Eurymedon.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: SILENCE, DARK_SLEEP, LIGHT_SLEEP, TERROR
    -- No DSP IMMUNITY bit for: TERROR
    -- SQL immunity fill only if pool currently 0 (desired mask 17)
    -- TODO(DSP): LSB xi.pet.setMobPet / callPets — no setMobPet binding here
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
