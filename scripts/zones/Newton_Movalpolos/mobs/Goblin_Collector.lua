-----------------------------------
-- Area: Newton Movalpolos
--   NM: Goblin Collector
-- Ported from LSB ee1f794 scripts/zones/Newton_Movalpolos/mobs/Goblin_Collector.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 18000);
    mob:setMobMod(MOBMOD_GIL_MAX, 18000);
    mob:setMod(MOD_TRIPLE_ATTACK, 20);
    -- LSB immunities: BIND, BLIND, DARK_SLEEP, LIGHT_SLEEP, GRAVITY, TERROR, PLAGUE, PARALYZE, SILENCE
    -- No DSP IMMUNITY bit for: TERROR, PLAGUE
    -- Shared Nyzul/other pool — no (or sleep-only) pool UPDATE.
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_ATT, 425);
    -- Shared pool — cmbDmgMult not updated pool-wide.
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
