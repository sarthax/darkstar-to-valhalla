-----------------------------------
-- EFFECT_SIRVENTE
-- Reduces enmity loss (Foe Sirvente). Power from song/merit.
-- Sources: LSB ee1f794 scripts/effects/sirvente.lua
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_ENMITY_LOSS_REDUCTION, effect:getPower());
end;

function onEffectTick(target,effect)
end;

function onEffectLose(target,effect)
    target:delMod(MOD_ENMITY_LOSS_REDUCTION, effect:getPower());
end;
