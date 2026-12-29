-----------------------------------
-- Area: The Eldieme Necropolis
--   NM: Skull of Pride
-- Ported from LSB ee1f794: NO_STANDBACK 1.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_NO_STANDBACK, 1);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_TRIPLE_ATTACK, 5);
    mob:setMod(MOD_STORETP, 50);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
