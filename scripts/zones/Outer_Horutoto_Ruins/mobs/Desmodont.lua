-----------------------------------
-- Area: Outer Horutoto Ruins
--   NM: Desmodont
-- Ported from LSB ee1f794: ADD_EFFECT Blind
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1,100) > 25) or target:hasStatusEffect(EFFECT_BLINDNESS)) then
        return 0,0,0;
    end
    target:addStatusEffect(EFFECT_BLINDNESS, 20, 0, 60);
    return SUBEFFECT_BLIND, msgBasic.ADD_EFFECT_STATUS, EFFECT_BLINDNESS;
end;

function onMobDeath(mob, player, isKiller)
end;
