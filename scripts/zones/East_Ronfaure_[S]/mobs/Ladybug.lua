-----------------------------------
-- Area: East Ronfaure [S]
--   Mob: Ladybug (placeholder for Skogs_Fru)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
