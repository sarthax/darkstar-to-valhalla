-----------------------------------
--
--    EFFECT_MANA_WALL
--    LSB scripts/effects/mana_wall.lua: -50% damage taken (MOD_DMG is /100 in DSP)
--
-----------------------------------
require("scripts/globals/status");

function onEffectGain(target,effect)
    target:addMod(MOD_DMG, -50);
end;

function onEffectTick(target,effect)
end;

function onEffectLose(target,effect)
    target:delMod(MOD_DMG, -50);
end;
