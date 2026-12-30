-----------------------------------
-- Area: Caedarva Mire
--  Mob: Mahjlaef the Paintorn
-- Ported from LSB ee1f794
-- ZNM/quest NM; skipped rage mixin (not in DSP)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
