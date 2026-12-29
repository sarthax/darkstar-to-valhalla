-----------------------------------
-- Area: Quicksand Caves
--   NM: Nussknacker
-- Ported from LSB ee1f794 scripts/zones/Quicksand_Caves/mobs/Nussknacker.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 6000);
    mob:setMobMod(MOBMOD_GIL_MAX, 6000);
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP, SILENCE
    -- SQL immunity fill only if pool currently 0 (desired mask 17)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- LSB BASE_DAMAGE_MULTIPLIER 150 -> cmbDmgMult SQL if default 100
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
