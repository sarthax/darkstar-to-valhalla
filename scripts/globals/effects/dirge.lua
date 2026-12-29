-----------------------------------
-- EFFECT_DIRGE
-- Reduces enmity (Adventurer's Dirge). Power from song/merit.
-- Sources: LSB ee1f794 scripts/effects/dirge.lua
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_ENMITY, -effect:getPower());
end;

function onEffectTick(target,effect)
end;

function onEffectLose(target,effect)
    target:delMod(MOD_ENMITY, -effect:getPower());
end;
