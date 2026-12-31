-----------------------------------
-- Area: Jugner Forest [S]
--    NM: Voirloup
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobSpawn(mob)
    mob:setMod(MOD_ACC, 590);
    mob:setMod(MOD_EVA, 590);
    mob:setMod(MOD_KICK_ATTACK, 5);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
