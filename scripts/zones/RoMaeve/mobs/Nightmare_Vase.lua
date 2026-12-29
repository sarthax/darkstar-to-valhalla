-----------------------------------
-- Area: RoMaeve
--   NM: Nightmare Vase
-- Ported from LSB ee1f794 scripts/zones/RoMaeve/mobs/Nightmare_Vase.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP, TERROR
    -- No DSP IMMUNITY bit for: TERROR
    -- SQL immunity fill only if pool currently 0 (desired mask 1)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- TODO(DSP): LSB *_RES_RANK mods — no MOD_*_RES_RANK in status.lua
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
