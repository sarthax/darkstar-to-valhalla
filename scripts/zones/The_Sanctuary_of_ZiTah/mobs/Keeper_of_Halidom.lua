-----------------------------------
-- Area: The Sanctuary of ZiTah
--   NM: Keeper of Halidom
-- Ported from LSB ee1f794 scripts/zones/The_Sanctuary_of_ZiTah/mobs/Keeper_of_Halidom.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default
--   and only when the pool is not shared by differently-named mobs in other zones.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose, unsupported RES_RANK
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- (no convertible init mods beyond SQL immunities)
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
