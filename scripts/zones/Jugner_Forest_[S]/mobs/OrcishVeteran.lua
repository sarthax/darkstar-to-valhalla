-----------------------------------
-- Area: Jugner Forest [S]
--   Mob: OrcishVeteran (placeholder for Drumskull)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
