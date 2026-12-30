-----------------------------------
-- Area: Batallia Downs [S]
--   NM: Habergoass
-- Ported from LSB ee1f794
-- Skipped: xi.hunts
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:addMod(MOD_REGAIN, 75);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
