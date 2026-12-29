-----------------------------------
-- Area: Oldton Movalpolos
--   NM: Bugbear Muscleman
-- Ported from LSB ee1f794 scripts/zones/Oldton_Movalpolos/mobs/Bugbear_Muscleman.lua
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
    mob:addMod(MOD_REGAIN, 400);
    mob:addMod(MOD_STORETP, 50);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
