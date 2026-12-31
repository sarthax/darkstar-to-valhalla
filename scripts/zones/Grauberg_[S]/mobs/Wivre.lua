-----------------------------------
-- Area: Grauberg [S]
--   Mob: Wivre (placeholder for Vasiliceratops)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
