-----------------------------------
-- Area: Rolanberry Fields [S]
--    NM: Dyinyinga
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
