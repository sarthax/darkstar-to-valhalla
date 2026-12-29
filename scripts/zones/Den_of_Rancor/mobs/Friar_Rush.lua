-----------------------------------
-- Area: Den of Rancor
--   NM: Friar Rush
-- Ported from LSB ee1f794 scripts/zones/Den_of_Rancor/mobs/Friar_Rush.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 9000);
    mob:setMobMod(MOBMOD_GIL_MAX, 9000);
    -- LSB immunities: SILENCE, LIGHT_SLEEP, DARK_SLEEP, STUN, TERROR, PETRIFY
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY
    -- Pool shared with Nyzul Isle — no pool UPDATE.
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- Pool shared with Nyzul Isle — no cmbDmgMult UPDATE.
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
