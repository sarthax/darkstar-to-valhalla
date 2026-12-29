-----------------------------------
-- Area: Mamook
--   NM: Zizzy Zillah
-- Ported from LSB ee1f794 scripts/zones/Mamook/mobs/Zizzy_Zillah.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP, TERROR, PLAGUE
    -- No DSP IMMUNITY bit for: TERROR, PLAGUE
    -- Shared Nyzul/other pool — no (or sleep-only) pool UPDATE.
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- Shared pool — cmbDmgMult not updated pool-wide.
    mob:setMod(MOD_REGAIN, 300);

end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
