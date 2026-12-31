-----------------------------------
-- Area: Grauberg [S]
--    NM: Kotan-kor_Kamuy
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
