-----------------------------------
--
-- EFFECT_ATTACK_BOOST
--
-- getPower()       = ATTP
-- getSubPower()    = RATTP
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    if (effect:getPower()>100) then
        effect:setPower(50);
    end
    if (effect:getSubPower()>100) then
        effect:setSubPower(50);
    end
    target:addMod(MOD_ATTP,effect:getPower());
    if (effect:getSubPower() > 0) then
        target:addMod(MOD_RATTP,effect:getSubPower());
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
    target:delMod(MOD_ATTP,effect:getPower());
    if (effect:getSubPower() > 0) then
        target:delMod(MOD_RATTP,effect:getSubPower());
    end
end;
