-----------------------------------
-- Area: Phanauet Channel
--   NM: Stubborn Dredvodd
-- Ported from LSB ee1f794 scripts/zones/Phanauet_Channel/mobs/Stubborn_Dredvodd.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    -- LSB immunities: SILENCE, LIGHT_SLEEP, DARK_SLEEP, TERROR, PLAGUE
    -- No DSP IMMUNITY bit for: TERROR, PLAGUE
    -- SQL immunity fill only if pool currently 0 (desired mask 17)
    -- TODO(DSP): LSB xi.pet.setMobPet / callPets — no setMobPet binding here
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
