-----------------------------------
--
--    EFFECT_CHARM
--
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    -- Chariot Brainjack charm applies a DoT via subPower.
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
    if (effect:getSubPower() > 0) then
        target:delMod(MOD_REGEN_DOWN, effect:getSubPower());
    end
    target:setTP(0);
    target:uncharm();
end;
