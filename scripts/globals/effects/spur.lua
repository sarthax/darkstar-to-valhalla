-----------------------------------
--
--    EFFECT_SPUR
--
-----------------------------------
require("scripts/globals/status");

function onEffectGain(target,effect)
    target:addMod(MOD_STORETP, effect:getPower());
    target:addMod(MOD_ATT, effect:getSubPower());
end;

function onEffectTick(target,effect)
end;

function onEffectLose(target,effect)
    target:delMod(MOD_STORETP, effect:getPower());
    target:delMod(MOD_ATT, effect:getSubPower());
end;
