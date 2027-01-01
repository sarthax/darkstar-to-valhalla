-----------------------------------
-- Area: La Vaule [S]
--   Mob: OrcishAugur (placeholder for AshmakerGotblu)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
