-----------------------------------
-- Area: Rolanberry Fields [S]
--    NM: Delicieuse_Delphine
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
