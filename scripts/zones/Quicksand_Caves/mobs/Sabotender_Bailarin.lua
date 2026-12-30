-----------------------------------
-- Area: Quicksand Caves
--   NM: Sabotender Bailarin
-- Ported from LSB ee1f794
-- Skipped: xi.hunts; BASE_DAMAGE_MULTIPLIER (no DSP mobmod; never edit existing pool rows)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 9000);
    mob:setMobMod(MOBMOD_GIL_MAX, 9000);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
