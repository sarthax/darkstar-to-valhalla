-----------------------------------
-- Area: Alzadaal Undersea Ruins
--  Mob: Nepionic Soulflayer
-- Ported from LSB ee1f794
-- Skipped: addImmunity, RES_RANK, BASE_DAMAGE_MULTIPLIER (never edit existing pool rows)
-----------------------------------
require("scripts/mixins/job_special");
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 35);
    mob:setMod(MOD_FASTCAST, 50);
    mob:setMod(MOD_REGAIN, 50);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMobMod(MOBMOD_NO_STANDBACK, 1);
    mob:setMod(MOD_ATT, 330);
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
end;
