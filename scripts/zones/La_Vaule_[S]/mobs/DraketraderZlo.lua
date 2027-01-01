-----------------------------------
-- Area: La Vaule [S]
--   NM: DraketraderZlo
-- Not ported: the repeated Jump pattern.
-----------------------------------
require("scripts/globals/status");

function onMobSpawn(mob)
    mob:setMod(MOD_REGAIN, 400);
end;

function onMobFight(mob, target)
    -- Attack rises once at half HP
    if (mob:getHPP() <= 50 and mob:getLocalVar("rage") == 0) then
        mob:setLocalVar("rage", 1);
        mob:addMod(MOD_ATT, 100);
    end;
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(7200, 18000));
end;
