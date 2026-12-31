-----------------------------------
-- Area: North Gustaberg [S]
--   Mob: Coppercap (placeholder for Gloomanita)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
