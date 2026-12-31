-----------------------------------
-- Area: East Ronfaure [S]
--   Mob: Battrap (placeholder for Goblintrap)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
