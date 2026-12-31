-----------------------------------
-- Area: Beaucedine Glacier [S]
--   Mob: Gargouille (placeholder for Grand_Goule)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
