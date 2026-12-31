-----------------------------------
-- Area: Vunkerl Inlet [S]
--    NM: Big_Bang
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobSpawn(mob)
    mob:setMod(MOD_MOVE, 12);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
