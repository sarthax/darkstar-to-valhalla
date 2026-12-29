-----------------------------------
-- Area: Castle Oztroja [S]
--   NM: Loo Kutto the Pensive
-- Ported from LSB ee1f794: HP-based STORETP (20 at 100% … 200 at ≤25%).
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/utils");
require("scripts/mixins/job_special");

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
    -- 100% HP -> 20 STORETP; 25% HP -> 200 STORETP (caps)
    local power = 20 + math.floor(utils.clamp(100 - mob:getHPP(), 0, 75) * 2.4);
    mob:setMod(MOD_STORETP, power);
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
    mob:setRespawnTime(math.random(7200, 14400)); -- LSB despawn 7200-14400s
end;
