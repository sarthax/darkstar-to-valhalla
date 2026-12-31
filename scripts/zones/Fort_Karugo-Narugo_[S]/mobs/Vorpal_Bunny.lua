-----------------------------------
-- Area: Fort Karugo-Narugo [S]
--   Mob: Vorpal_Bunny (placeholder for Ratatoskr)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
