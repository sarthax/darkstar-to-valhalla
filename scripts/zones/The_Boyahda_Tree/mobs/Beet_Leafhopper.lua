-----------------------------------
-- Area: The Boyahda Tree
--   NM: Beet Leafhopper
-- Ported from LSB ee1f794 scripts/zones/The_Boyahda_Tree/mobs/Beet_Leafhopper.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default
--   and only when the pool is not shared by differently-named mobs in other zones.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose, unsupported RES_RANK
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- LSB BASE_DAMAGE_MULTIPLIER 150 -> cmbDmgMult SQL if default 100 and pool safe
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
