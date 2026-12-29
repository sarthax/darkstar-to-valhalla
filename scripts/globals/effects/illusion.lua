-----------------------------------
--
--    EFFECT_ILLUSION
--
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:costume(effect:getPower());
    if (effect:getSubPower() > 0) then
        target:addMod(MOD_REGEN_DOWN, effect:getSubPower());
    end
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
    target:costume(0);
    if (effect:getSubPower() > 0) then
        target:delMod(MOD_REGEN_DOWN, effect:getSubPower());
    end
end;
