-----------------------------------
--
-- EFFECT_TOMAHAWK
-- Increases physical and magical damage taken (SDT-style) by power %.
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_DMGPHYS, effect:getPower());
    target:addMod(MOD_DMGMAGIC, effect:getPower());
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
    target:delMod(MOD_DMGPHYS, effect:getPower());
    target:delMod(MOD_DMGMAGIC, effect:getPower());
end;
