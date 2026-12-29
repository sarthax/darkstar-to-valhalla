-----------------------------------
-- Area: Alzadaal Undersea Ruins
--   NM: Cookieduster Lipiroon
-- Ported from LSB ee1f794 scripts/zones/Alzadaal_Undersea_Ruins/mobs/Cookieduster_Lipiroon.lua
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

-- LSB also has spell/skill-choose or additional-effect tables — not ported.

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
