-----------------------------------
-- Area: Waughroon Shrine
--   NM: Flesh Eater
-- Ported from LSB ee1f794 (BCNM: The Worm's Turn)
-- Skipped: spell-choose, xi.hunts
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_CHARMABLE, 1);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_STANDBACK_COOL, 0);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 27);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
