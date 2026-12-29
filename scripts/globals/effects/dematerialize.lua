-----------------------------------
--
--    EFFECT_DEMATERIALIZE
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_UDMGPHYS,-10000);
    target:addMod(MOD_UDMGMAGIC,-10000);
    target:addMod(MOD_UDMGBREATH,-10000);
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
    target:delMod(MOD_UDMGPHYS,-10000);
    target:delMod(MOD_UDMGMAGIC,-10000);
    target:delMod(MOD_UDMGBREATH,-10000);
end;
