-----------------------------------
-- Area: La Vaule [S]
--   NM: All-seeingOnyx
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(7200, 14400));
end;
