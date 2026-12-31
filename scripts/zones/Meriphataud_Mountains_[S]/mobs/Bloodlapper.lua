-----------------------------------
--  NM: Bloodlapper
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 1800);
end;

function onMobDeath(mob, player, isKiller)
end;
