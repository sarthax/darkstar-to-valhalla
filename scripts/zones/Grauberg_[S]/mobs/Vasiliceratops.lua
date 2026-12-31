-----------------------------------
-- Area: Grauberg [S]
--    NM: Vasiliceratops
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobSpawn(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 100);
    mob:speed(100);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
