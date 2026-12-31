-----------------------------------
-- Area: West Sarutabaruta [S]
--    NM: Jeduah
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
