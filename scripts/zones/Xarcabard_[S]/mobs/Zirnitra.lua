-----------------------------------
--  NM: Zirnitra
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

mixins = { require("scripts/mixins/families/amphiptere") }

function onMobSpawn(mob)
    mob:setMod(MOD_REGEN, 50);
    mob:setMod(MOD_REGAIN, 100);
    mob:setMod(MOD_WIND_ABSORB, 100);
    mob:setLocalVar("hasEngaged", 0);
end;

function onMobEngaged(mob, target)
    mob:setLocalVar("hasEngaged", 1);
end;

function onMobRoam(mob)
    -- leaves once everyone has dropped it
    if (mob:getLocalVar("hasEngaged") == 1) then
        mob:setLocalVar("hasEngaged", 0);
        DespawnMob(mob:getID());
    end
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(14400, 18000));
end;
