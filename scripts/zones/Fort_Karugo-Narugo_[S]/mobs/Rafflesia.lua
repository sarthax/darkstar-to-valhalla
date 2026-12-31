-----------------------------------
-- Area: Fort Karugo-Narugo [S]
--   Mob: Rafflesia (placeholder for Kirtimukha)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
