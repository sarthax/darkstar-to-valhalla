-----------------------------------
--
--    EFFECT_RESTRAINT
--
-----------------------------------
require("scripts/globals/status");

function onEffectGain(target,effect)
end;

function onEffectTick(target,effect)
end;

function onEffectLose(target,effect)
    local bonus = effect:getPower();
    if (bonus > 0) then
        target:delMod(MOD_ALL_WSDMG_FIRST_HIT, bonus);
    end
end;
