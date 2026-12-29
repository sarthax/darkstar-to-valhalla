-----------------------------------
-- Area: Pashhow Marshlands [S]
--   NM: Sugaar
-- Ported from LSB ee1f794 scripts/zones/Pashhow_Marshlands_[S]/mobs/Sugaar.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: BIND, BLIND, PETRIFY, GRAVITY, SILENCE, LIGHT_SLEEP, DARK_SLEEP
    -- No DSP IMMUNITY bit for: PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 87)
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
