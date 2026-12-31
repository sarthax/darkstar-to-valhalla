-----------------------------------
--  NM: Olgoi-Khorkhoi
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 170);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 15);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(5400, 7200));
end;
