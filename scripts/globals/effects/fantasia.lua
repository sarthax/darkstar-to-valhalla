-----------------------------------
--
--    EFFECT_FANTASIA
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_BLINDRES,effect:getPower());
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
    target:delMod(MOD_BLINDRES,effect:getPower());
    target:delMod(MOD_CHR,effect:getSubPower());
end;
