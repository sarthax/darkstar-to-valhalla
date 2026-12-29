-----------------------------------
-- Area: Castle Zvahl Baileys
--   NM: Marquis Andrealphus
-- Ported from LSB ee1f794 scripts/zones/Castle_Zvahl_Baileys/mobs/Marquis_Andrealphus.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP, BIND, BLIND, PETRIFY, GRAVITY, SLOW, STUN, SILENCE, POISON, ELEGY, PLAGUE, TERROR
    -- No DSP IMMUNITY bit for: PETRIFY, PLAGUE, TERROR
    -- SQL immunity fill only if pool currently 0 (desired mask 991)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    JobSpecialMix.onEngage(mob);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    JobSpecialMix.onFight(mob, target);
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
