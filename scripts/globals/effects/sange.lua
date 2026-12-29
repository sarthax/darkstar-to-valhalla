-----------------------------------
--
--    EFFECT_SANGE
--    Merit RACC while active. LSB also sets DAKEN=100; DSP has no MOD_DAKEN yet.
--
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    local accuracy = target:getMerit(MERIT_SANGE);
    target:addMod(MOD_RACC, accuracy);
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
    local accuracy = target:getMerit(MERIT_SANGE);
    target:delMod(MOD_RACC, accuracy);
end;
