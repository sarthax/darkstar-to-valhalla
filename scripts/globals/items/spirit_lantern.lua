-----------------------------------------
-- ID: 18240
-- Item: Spirit Lantern
-- Item Effect: Magic Attack +10
-- Duration: 3 Minutes
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/spirit_lantern.lua
-- via DSP talaria.lua ENCHANTMENT pattern.
-----------------------------------------

require("scripts/globals/status");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    return 0;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    if (target:hasStatusEffect(EFFECT_ENCHANTMENT) == false) then
        target:addStatusEffect(EFFECT_ENCHANTMENT,0,0,180,18240);
    end
end;

-----------------------------------------
-- onEffectGain Action
-----------------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_MATT, 10);
end;

-----------------------------------------
-- onEffectLose Action
-----------------------------------------

function onEffectLose(target,effect)
    target:delMod(MOD_MATT, 10);
end;
