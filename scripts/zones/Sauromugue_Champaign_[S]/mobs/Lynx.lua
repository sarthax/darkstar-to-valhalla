-----------------------------------
-- Area: Sauromugue Champaign [S]
--   Mob: Lynx (placeholder for Balam-Quitz)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
