-----------------------------------
-- Area: Uleguerand Range
--   NM: Bonnacon
-- Ported from LSB ee1f794: ADD_EFFECT Stun ~65%
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1,100) > 65) or target:hasStatusEffect(EFFECT_STUN)) then
        return 0,0,0;
    end
    local duration = math.random(5, 15);
    target:addStatusEffect(EFFECT_STUN, 1, 0, duration);
    return SUBEFFECT_STUN, msgBasic.ADD_EFFECT_STATUS, EFFECT_STUN;
end;

function onMobDeath(mob, player, isKiller)
end;
