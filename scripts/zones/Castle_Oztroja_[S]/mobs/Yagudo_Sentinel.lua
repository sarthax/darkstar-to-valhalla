-----------------------------------
-- Area: Castle Oztroja [S]
--   Mob: Yagudo_Sentinel (placeholder for Zhuu_Buxu_the_Silent and Aa_Xalmo_the_Savage)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
