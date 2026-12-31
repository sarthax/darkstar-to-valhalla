-----------------------------------
-- Area: Fort Karugo-Narugo [S]
--   Mob: Dragonfly (placeholder for Demoiselle_Desolee)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
