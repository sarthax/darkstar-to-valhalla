-----------------------------------
-- Area: Batallia Downs [S]
--    NM: Burlibix_Brawnback
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobSpawn(mob)
    mob:setMod(MOD_STUNRES, 50);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
