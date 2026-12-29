-----------------------------------
-- Area: Jugner Forest
--   NM: Meteormauler Zhagtegg
-- Ported from LSB ee1f794: UDMG* -5000; respawn 75600-76200 on init + despawn
-----------------------------------
require("scripts/globals/status");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setRespawnTime(75600 + math.random(0, 600));
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMod(MOD_UDMGPHYS, -5000);
    mob:setMod(MOD_UDMGRANGE, -5000);
    mob:setMod(MOD_UDMGBREATH, -5000);
    mob:setMod(MOD_UDMGMAGIC, -5000);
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

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setRespawnTime(75600 + math.random(0, 600)); -- 21h + 10m window
end;
