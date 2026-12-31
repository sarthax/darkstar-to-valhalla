-----------------------------------
-- Area: Sauromugue Champaign [S]
--    NM: Balam-Quitz
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
