-----------------------------------
-- Area: Sea Serpent Grotto
--   NM: Pahh the Gullcaller
-- Ported from LSB ee1f794 scripts/zones/Sea_Serpent_Grotto/mobs/Pahh_the_Gullcaller.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_GIL_MIN, 3600);
    mob:setMobMod(MOBMOD_GIL_MAX, 3600);
    -- LSB immunities: SILENCE, LIGHT_SLEEP, DARK_SLEEP, TERROR, PETRIFY
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 17)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 150);
    -- LSB BASE_DAMAGE_MULTIPLIER 150 -> cmbDmgMult SQL if default 100
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
