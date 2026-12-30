-----------------------------------
-- Area: Vunkerl Inlet [S]
--   NM: Big Bang
-- Ported from LSB ee1f794
-- Skipped: xi.hunts; MOVE_SPEED_STACKABLE -> MOD_MOVE
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_MOVE, 12);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
