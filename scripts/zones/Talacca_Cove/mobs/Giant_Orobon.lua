-----------------------------------
-- Area: Talacca Cove
--   NM: Giant Orobon
-- Ported from LSB ee1f794
-- Skipped: families/orobon mixin (not in DSP tree), xi.hunts
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
