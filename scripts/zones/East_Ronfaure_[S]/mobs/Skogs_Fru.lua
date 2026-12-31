-----------------------------------
-- Area: East Ronfaure [S]
--    NM: Skogs_Fru
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
