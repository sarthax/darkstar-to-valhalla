-----------------------------------
-- Area: Vunkerl Inlet [S]
--   Mob: Gigas_Helmsman (placeholder for Pallas)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
