-----------------------------------
--
-- EFFECT_DIVINE_EMBLEM
-- Mirrors LandSandBoat scripts/effects/divine_emblem.lua
--
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onEffectGain(target, effect)
    target:delStatusEffectSilent(EFFECT_DARK_SEAL);
    target:delStatusEffectSilent(EFFECT_DIVINE_SEAL);
    target:delStatusEffectSilent(EFFECT_ELEMENTAL_SEAL);
end;

function onEffectTick(target, effect)
end;

function onEffectLose(target, effect)
end;
