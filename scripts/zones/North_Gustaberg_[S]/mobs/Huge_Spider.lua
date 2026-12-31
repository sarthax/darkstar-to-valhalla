-----------------------------------
-- Area: North Gustaberg [S]
--   Mob: Huge_Spider (placeholder for Ankabut)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
