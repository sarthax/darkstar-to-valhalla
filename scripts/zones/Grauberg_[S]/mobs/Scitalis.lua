-----------------------------------
-- Area: Grauberg [S]
--   NM: Scitalis
-- Ported from LSB ee1f794 scripts/zones/Grauberg_[S]/mobs/Scitalis.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 50);
    -- LSB immunities: GRAVITY, SILENCE, SLOW, DARK_SLEEP, PETRIFY
    -- No DSP IMMUNITY bit for: PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 147)
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
