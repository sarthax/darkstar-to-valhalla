-----------------------------------
-- Area: Pashhow Marshlands [S]
--   Mob: Lou_Carcolh (placeholder for Nommo)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
