-----------------------------------
-- Area: Qu'Bia Arena
--  Mob: Ancient Warrior
-- Mission 5-1 BCNM
-- Ported from LSB ee1f794
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 0);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
