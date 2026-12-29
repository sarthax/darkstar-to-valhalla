-----------------------------------
-- Area: Qufim Island
--   NM: Dosetsu Tree
-- Ported from LSB ee1f794 scripts/zones/Qufim_Island/mobs/Dosetsu_Tree.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: SILENCE, PARALYZE, LIGHT_SLEEP, DARK_SLEEP, BIND, BLIND, GRAVITY, TERROR, PLAGUE, SLOW
    -- No DSP IMMUNITY bit for: TERROR, PLAGUE
    -- SQL immunity fill only if pool currently 0 (desired mask 247)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
