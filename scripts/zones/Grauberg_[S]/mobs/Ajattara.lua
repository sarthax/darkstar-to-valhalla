-----------------------------------
-- Area: Grauberg [S]
--   Mob: Ajattara (placeholder for Scitalis)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
