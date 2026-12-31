-----------------------------------
-- Area: Jugner Forest [S]
--   Mob: DecrepitGnole (placeholder for Voirloup)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
