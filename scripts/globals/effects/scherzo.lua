-----------------------------------
--
--    EFFECT_SCHERZO
--    TODO: MOD_CRITICAL_DAMAGE_REDUCTION (severe damage mitigation)
--
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    -- AUGMENT_SONG_STAT buff (0 when unset)
    target:addMod(MOD_VIT, effect:getSubPower());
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
    target:delMod(MOD_VIT, effect:getSubPower());
end;
