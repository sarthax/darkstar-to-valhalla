-----------------------------------
-- Area: Yuhtunga Jungle
--   NM: Mischievous Micholas
-- Ported from LSB ee1f794 scripts/zones/Yuhtunga_Jungle/mobs/Mischievous_Micholas.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default
--   and only when the pool is not shared by differently-named mobs in other zones.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose, unsupported RES_RANK
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: SILENCE, LIGHT_SLEEP, DARK_SLEEP, TERROR, PETRIFY
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY
    -- Desired immunity mask 17 (SQL only if pool safe + currently 0)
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
