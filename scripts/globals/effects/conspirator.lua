-----------------------------------
--
-- EFFECT_CONSPIRATOR
-- Mirrors LandSandBoat scripts/effects/conspirator.lua
--
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onEffectGain(target, effect)
    target:addMod(MOD_SUBTLE_BLOW, effect:getPower());
    target:addMod(MOD_ACC, effect:getSubPower());
end;

function onEffectTick(target, effect)
end;

function onEffectLose(target, effect)
    target:delMod(MOD_SUBTLE_BLOW, effect:getPower());
    target:delMod(MOD_ACC, effect:getSubPower());
end;
