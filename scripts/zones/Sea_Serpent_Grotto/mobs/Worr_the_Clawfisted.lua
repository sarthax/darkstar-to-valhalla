-----------------------------------
-- Area: Sea Serpent Grotto
--   NM: Worr the Clawfisted
-- Ported from LSB ee1f794 scripts/zones/Sea_Serpent_Grotto/mobs/Worr_the_Clawfisted.lua
-- Immunities: DB-only in DSP (mob_pools.immunity); see sql/slices/nm-scripts-1/
-- LSB BASE_DAMAGE_MULTIPLIER 150 -> cmbDmgMult in slice SQL (no Lua MOBMOD)
-- Skipped: xi.hunts, addImmunity Lua, unsupported RES_RANK / SONG_SPELLCASTING_TIME mods
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_GIL_MIN, 4800);
    mob:setMobMod(MOBMOD_GIL_MAX, 4800);
    -- LSB immunities: SILENCE, LIGHT_SLEEP, DARK_SLEEP, TERROR, PETRIFY
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY (SQL mask cannot encode these)
    -- Applied via mob_pools.immunity = 17 (SLEEP=1 SILENCE=16 STUN=8 etc.)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    -- LSB: captures show a large VIT boost
    mob:setMod(MOD_VIT, 50);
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
