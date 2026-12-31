-----------------------------------
-- Area: Xarcabard [S]
--   Mob: Dire_Gargouille (placeholder for Graoully)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
