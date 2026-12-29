-----------------------------------
--
--    EFFECT_FLASHY_SHOT
--
-----------------------------------
require("scripts/globals/status");

function onEffectGain(target,effect)
    local boost = target:getMerit(MERIT_FLASHY_SHOT);
    target:addMod(MOD_RATTP, boost);
    target:addMod(MOD_ENMITY, 50);
end;

function onEffectTick(target,effect)
end;

function onEffectLose(target,effect)
    local boost = target:getMerit(MERIT_FLASHY_SHOT);
    target:delMod(MOD_RATTP, boost);
    target:delMod(MOD_ENMITY, 50);
end;
