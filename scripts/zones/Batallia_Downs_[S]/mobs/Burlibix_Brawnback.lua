-----------------------------------
-- Area: Batallia Downs [S]
--    NM: Burlibix_Brawnback
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
