-----------------------------------
-- Area: Beaucedine Glacier [S]
--   Mob: Gigas Pelter (two of them are Becut placeholders)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
