-----------------------------------
--
--    EFFECT_PASTORAL
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_POISONRES,effect:getPower());
    target:addMod(MOD_DEX,effect:getSubPower());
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
    target:delMod(MOD_POISONRES,effect:getPower());
    target:delMod(MOD_DEX,effect:getSubPower());
end;
