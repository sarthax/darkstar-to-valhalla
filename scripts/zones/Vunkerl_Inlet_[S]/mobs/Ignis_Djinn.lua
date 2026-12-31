-----------------------------------
-- Area: Vunkerl Inlet [S]
--   Mob: Ignis_Djinn (placeholder for Big_Bang)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
