-----------------------------------
-- Area: The Boyahda Tree
--   NM: Unut
-- Ported from LSB ee1f794 scripts/zones/The_Boyahda_Tree/mobs/Unut.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 3600);
    mob:setMobMod(MOBMOD_GIL_MAX, 3600);
    -- LSB immunities: DARK_SLEEP
    -- Shared Nyzul/DadoughVanguar pool — no pool UPDATE.
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- Shared pool — cmbDmgMult not updated pool-wide.
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
