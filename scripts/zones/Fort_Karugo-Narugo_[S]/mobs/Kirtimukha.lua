-----------------------------------
-- Area: Fort Karugo-Narugo [S]
--    NM: Kirtimukha
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
