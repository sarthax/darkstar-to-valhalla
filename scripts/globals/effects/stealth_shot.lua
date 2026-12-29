-----------------------------------
--
--    EFFECT_STEALTH_SHOT
--
-----------------------------------
require("scripts/globals/status");

function onEffectGain(target,effect)
    target:addMod(MOD_ENMITY, -target:getMerit(MERIT_STEALTH_SHOT));
end;

function onEffectTick(target,effect)
end;

function onEffectLose(target,effect)
    target:delMod(MOD_ENMITY, -target:getMerit(MERIT_STEALTH_SHOT));
end;
