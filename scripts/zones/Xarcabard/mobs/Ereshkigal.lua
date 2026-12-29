-----------------------------------
-- Area: Xarcabard
--   NM: Ereshkigal
-- Ported from LSB ee1f794 scripts/zones/Xarcabard/mobs/Ereshkigal.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: PARALYZE
    -- SQL immunity fill only if pool currently 0 (desired mask 32)
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
