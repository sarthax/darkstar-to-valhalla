-----------------------------------
-- Area: Rolanberry Fields [S]
--   Mob: Ochu (placeholder for Delicieuse_Delphine)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
