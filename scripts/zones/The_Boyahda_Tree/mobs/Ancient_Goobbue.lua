-----------------------------------
-- Area: The Boyahda Tree
--   NM: Ancient Goobbue
-- Ported from LSB ee1f794 scripts/zones/The_Boyahda_Tree/mobs/Ancient_Goobbue.lua
-- Immunities: DB-only in DSP (mob_pools.immunity); see sql/slices/nm-scripts-1/
-- Skipped: xi.hunts, addImmunity Lua, unsupported RES_RANK / SONG_SPELLCASTING_TIME mods
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 20000);
    mob:setMobMod(MOBMOD_GIL_MAX, 20000);
    -- LSB mixins/draw_in → MOBMOD_DRAW_IN (see Voluptuous_Vivian)
    mob:setMobMod(MOBMOD_DRAW_IN, 1);
    -- LSB immunities: TERROR, SILENCE, DARK_SLEEP, LIGHT_SLEEP, PETRIFY
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY (SQL mask cannot encode these)
    -- Applied via mob_pools.immunity = 17 (SLEEP=1 SILENCE=16 STUN=8 etc.)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMod(MOD_CRITHITRATE, 25);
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

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module in this tree; skipped.
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(75600, 86400)); -- LSB 75600-86400s
end;
