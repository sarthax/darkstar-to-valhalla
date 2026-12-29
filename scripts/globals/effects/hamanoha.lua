-----------------------------------
--
-- EFFECT_HAMANOHA
--
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onEffectGain(target, effect)
    target:addMod(MOD_ACC, 20);
    target:addMod(MOD_EVA, 20);
    target:addMod(MOD_MACC, 20);
    target:addMod(MOD_MEVA, 20);
    target:addMod(MOD_REGAIN_DOWN, 20);
end;

function onEffectTick(target, effect)
end;

function onEffectLose(target, effect)
    target:delMod(MOD_ACC, 20);
    target:delMod(MOD_EVA, 20);
    target:delMod(MOD_MACC, 20);
    target:delMod(MOD_MEVA, 20);
    target:delMod(MOD_REGAIN_DOWN, 20);
end;
