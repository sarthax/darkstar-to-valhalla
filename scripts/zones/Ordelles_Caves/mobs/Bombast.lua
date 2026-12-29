-----------------------------------
-- Area: Ordelles Caves
--   NM: Bombast
-- Ported from LSB ee1f794: AUTO_SPIKES + Blaze Spikes 15
-----------------------------------
require("scripts/globals/status");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_AUTO_SPIKES, 1);
    mob:addStatusEffect(EFFECT_BLAZE_SPIKES, 15, 0, 0);
    local effect = mob:getStatusEffect(EFFECT_BLAZE_SPIKES);
    if (effect ~= nil) then
        effect:setFlag(32); -- EFFECTFLAG_DEATH (Ramponneau pattern)
    end
end;

function onMobDeath(mob, player, isKiller)
end;
