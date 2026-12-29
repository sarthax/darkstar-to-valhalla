-----------------------------------------
-- ID: 18239
-- Item: Healing Feather
-- Duration: 180 seconds
-----------------------------------------
-- CURE_POTENCY +15
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/healing_feather.lua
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
        target:addStatusEffect(EFFECT_ENCHANTMENT,0,0,180,18239);
    end
end;

-----------------------------------------
-- onEffectGain Action
-----------------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_CURE_POTENCY, 15);
end;

-----------------------------------------
-- onEffectLose Action
-----------------------------------------

function onEffectLose(target,effect)
    target:delMod(MOD_CURE_POTENCY, 15);
end;
