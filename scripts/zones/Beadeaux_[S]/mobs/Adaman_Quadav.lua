-----------------------------------
-- Area: Beadeaux [S]
--   Mob: Adaman_Quadav (placeholder for Ea_Tho_Cruelheart and Ba_Tho_Mercifulheart)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
