-----------------------------------
--
-- EFFECT_CONFRONTATION
--
-----------------------------------
require("scripts/globals/status");

function onEffectGain(target, effect)
    local pet = target:getPet();
    if (pet ~= nil) then
        pet:addStatusEffect(EFFECT_CONFRONTATION, effect:getPower(), 0, effect:getDuration());
    end
end;

function onEffectTick(target, effect)
end;

function onEffectLose(target, effect)
    local pet = target:getPet();
    if (pet ~= nil) then
        pet:delStatusEffect(EFFECT_CONFRONTATION);
    end
end;
