-----------------------------------
-- Area: Throne Room
--   NM: Duke Amduscias
-- Ported from LSB ee1f794 (BCNM: Kindred Spirits)
-- Skipped: RES_RANK, spell-choose, xi.hunts
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_MAGIC_COOL, 20);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
