-----------------------------------
-- Area: Pashhow Marshlands [S]
--   Mob: Virulent_Peiste (placeholder for Sugaar)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
