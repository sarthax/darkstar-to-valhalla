-----------------------------------
-- Area: Balga's Dais
--   NM: Dvorovoi
-- Ported from LSB ee1f794 (BCNM: Steamed Sprouts)
-- Skipped: spell-choose, xi.hunts
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_MAGIC_COOL, 60);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
