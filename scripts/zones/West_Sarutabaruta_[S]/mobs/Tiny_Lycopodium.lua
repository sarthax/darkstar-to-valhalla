-----------------------------------
-- Area: West Sarutabaruta [S]
--   Mob: Tiny_Lycopodium (placeholder for Jeduah)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
