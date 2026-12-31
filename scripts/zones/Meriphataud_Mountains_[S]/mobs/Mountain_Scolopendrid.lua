-----------------------------------
-- Area: Meriphataud Mountains [S]
--   Mob: Mountain_Scolopendrid (placeholder for Centipedal_Centruroides)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
