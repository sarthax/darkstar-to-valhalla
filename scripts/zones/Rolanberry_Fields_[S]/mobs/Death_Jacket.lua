-----------------------------------
-- Area: Rolanberry Fields [S]
--   Mob: Death_Jacket (placeholder for Erle)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
