-----------------------------------
-- Area: Den of Rancor
--   NM: Mokumokuren
-- Ported from LSB ee1f794
-----------------------------------
require("scripts/globals/status");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

function onMobDeath(mob, player, isKiller)
end;
