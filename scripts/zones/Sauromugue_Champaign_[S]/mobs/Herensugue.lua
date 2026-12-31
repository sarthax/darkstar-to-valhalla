-----------------------------------
--  NM: Herensugue
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobSpawn(mob)
    mob:setMod(MOD_TRIPLE_ATTACK, 90);
    mob:setMod(MOD_REGAIN, 75);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(7200, 14400));
end;
