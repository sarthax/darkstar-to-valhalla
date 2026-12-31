-----------------------------------
--  NM: Tiffenotte
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(7200, 8400));
end;
