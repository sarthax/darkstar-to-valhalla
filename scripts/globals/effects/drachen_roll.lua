-----------------------------------
--
--    EFFECT_DRACHEN_ROLL
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addPetMod(MOD_ACC, effect:getPower());
    target:addPetMod(MOD_RACC, effect:getPower());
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
    target:delPetMod(MOD_ACC, effect:getPower());
    target:delPetMod(MOD_RACC, effect:getPower());
end;
