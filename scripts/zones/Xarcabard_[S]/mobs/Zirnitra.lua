-----------------------------------
-- Area: Xarcabard [S]
--   NM: Zirnitra
-- Ported from LSB ee1f794: REGEN/REGAIN/WIND_ABSORB; despawn after return to roam.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_REGEN, 50);
    mob:setMod(MOD_REGAIN, 100);
    mob:setMod(MOD_WIND_ABSORB, 100);
    mob:setLocalVar("hasEngaged", 0);
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    mob:setLocalVar("hasEngaged", 1);
end;

-----------------------------------
-- onMobRoam
-----------------------------------

function onMobRoam(mob)
    -- LSB: after party wipe / disengage, despawn when roaming again
    if (mob:getLocalVar("hasEngaged") == 1) then
        mob:setLocalVar("hasEngaged", 0);
        DespawnMob(mob:getID());
    end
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
    mob:setRespawnTime(math.random(14400, 18000)); -- LSB 14400-18000s
end;
