-----------------------------------
-- Area: Batallia Downs [S]
--   Mob: Goblin_Blastmaster (placeholder for Burlibix_Brawnback)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
