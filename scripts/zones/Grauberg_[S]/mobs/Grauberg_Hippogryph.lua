-----------------------------------
-- Area: Grauberg [S]
--   Mob: Grauberg_Hippogryph (placeholder for Kotan-kor_Kamuy)
-----------------------------------
require("scripts/globals/wotg_lottery");

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgPlaceholderDespawn(mob);
end;
