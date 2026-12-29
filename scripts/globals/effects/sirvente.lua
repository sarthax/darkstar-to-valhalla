-----------------------------------
--
--    EFFECT_SIRVENTE
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_ENMITY_LOSS_REDUCTION,effect:getPower());
    target:addMod(MOD_CHR,effect:getSubPower());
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
    target:delMod(MOD_ENMITY_LOSS_REDUCTION,effect:getPower());
    target:delMod(MOD_CHR,effect:getSubPower());
end;
