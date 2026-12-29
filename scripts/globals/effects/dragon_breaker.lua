-----------------------------------
--
--    EFFECT_DRAGON_BREAKER
--    Debuff: reduces ACC/EVA/MACC/MEVA/STORETP by power
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    local power = effect:getPower();
    target:delMod(MOD_ACC,power);
    target:delMod(MOD_EVA,power);
    target:delMod(MOD_MACC,power);
    target:delMod(MOD_MEVA,power);
    target:delMod(MOD_STORETP,power);
end;

-----------------------------------
-- onEffectTick Action
-----------------------------------

function onEffectTick(target,effect)
end;

-----------------------------------
-- onEffectLose Action
-----------------------------------

function onEffectLose(target,effect)
    local power = effect:getPower();
    target:addMod(MOD_ACC,power);
    target:addMod(MOD_EVA,power);
    target:addMod(MOD_MACC,power);
    target:addMod(MOD_MEVA,power);
    target:addMod(MOD_STORETP,power);
end;
