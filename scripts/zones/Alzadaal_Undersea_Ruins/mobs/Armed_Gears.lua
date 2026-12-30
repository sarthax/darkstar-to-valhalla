-----------------------------------
-- Area: Alzadaal Undersea Ruins
--  Mob: Armed Gears
-- Ported from LSB ee1f794
-- Skipped: random elemental absorb todo from LSB
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");
mixins = { require("scripts/mixins/families/gears") };

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
    mob:addMod(MOD_MDEF, 60);
    mob:addMod(MOD_DEF, 60);
    mob:AnimationSub(0);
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

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
