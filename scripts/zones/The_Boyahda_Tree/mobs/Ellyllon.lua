-----------------------------------
-- Area: The Boyahda Tree
--   NM: Ellyllon
-- Ported from LSB ee1f794 scripts/zones/The_Boyahda_Tree/mobs/Ellyllon.lua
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
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 125);
    -- LSB BASE_DAMAGE_MULTIPLIER 150 -> cmbDmgMult SQL if default 100
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
