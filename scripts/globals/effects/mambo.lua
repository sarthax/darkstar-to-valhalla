-----------------------------------
--    
--    EFFECT_MAMBO
--
-----------------------------------
require("scripts/globals/status");
-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_EVA, effect:getPower());
    target:addMod(MOD_AGI, effect:getSubPower()); -- AUGMENT_SONG_STAT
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
    target:delMod(MOD_EVA, effect:getPower());
    target:delMod(MOD_AGI, effect:getSubPower());
end;