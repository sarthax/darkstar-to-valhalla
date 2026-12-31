-----------------------------------
-- Area: Rolanberry Fields [S]
--   Mob: Scabrous_Slug (placeholder for Dyinyinga)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
