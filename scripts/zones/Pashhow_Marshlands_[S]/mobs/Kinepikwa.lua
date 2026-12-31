-----------------------------------
--  NM: Kinepikwa
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
end;

function onMobDeath(mob, player, isKiller)
end;
