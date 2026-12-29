-----------------------------------
--
--    EFFECT_IMPETUS
--    Stacks tracked in src/map/attack.cpp & battleentity.cpp
--
-----------------------------------
require("scripts/globals/status");

function onEffectGain(target,effect)
end;

function onEffectTick(target,effect)
end;

function onEffectLose(target,effect)
    local stacks = effect:getPower();
    if (stacks > 0) then
        target:delMod(MOD_ATT, stacks * 2);
        target:delMod(MOD_CRITHITRATE, stacks);
    end
end;
