-----------------------------------
--
-- EFFECT_BLOOD_RAGE
-- Mirrors LandSandBoat scripts/effects/blood_rage.lua
--
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onEffectGain(target, effect)
    target:addMod(MOD_CRITHITRATE, effect:getPower());
end;

function onEffectTick(target, effect)
end;

function onEffectLose(target, effect)
    target:delMod(MOD_CRITHITRATE, effect:getPower());
end;
