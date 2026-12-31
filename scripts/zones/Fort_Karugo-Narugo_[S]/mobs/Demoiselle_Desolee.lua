-----------------------------------
-- Area: Fort Karugo-Narugo [S]
--    NM: Demoiselle_Desolee
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
