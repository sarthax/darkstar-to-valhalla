-----------------------------------
-- Area: Batallia Downs [S]
--   Mob: Ba (placeholder for Habergoass)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
