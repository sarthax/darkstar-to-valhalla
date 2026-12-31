-----------------------------------
-- Area: Meriphataud Mountains [S]
--    NM: Centipedal_Centruroides
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
