-----------------------------------
-- Area: Quicksand Caves
--   NM: Centurio X-I
-- Ported from LSB ee1f794 scripts/zones/Quicksand_Caves/mobs/Centurio_X-I.lua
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
    mob:setMobMod(MOBMOD_GIL_MIN, 3000);
    mob:setMobMod(MOBMOD_GIL_MAX, 3000);
    mob:setMobMod(MOBMOD_MUG_GIL, 630);
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP, PETRIFY, TERROR, SILENCE
    -- No DSP IMMUNITY bit for: PETRIFY, TERROR (SQL mask cannot encode these)
    -- Applied via mob_pools.immunity = 17 (SLEEP=1 SILENCE=16 STUN=8 etc.)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:addMod(MOD_SPELLINTERRUPT, 25);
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
