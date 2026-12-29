-----------------------------------
--
-- Effect: Multi Strikes
-- Tier 2 = Triple Attack; otherwise Double Attack (LSB ee1f794)
--
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    if (effect:getTier() == 2) then
        target:addMod(MOD_TRIPLE_ATTACK, effect:getPower());
    else
        target:addMod(MOD_DOUBLE_ATTACK, effect:getPower());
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
    if (effect:getTier() == 2) then
        target:delMod(MOD_TRIPLE_ATTACK, effect:getPower());
    else
        target:delMod(MOD_DOUBLE_ATTACK, effect:getPower());
    end
end;
