-----------------------------------------
-- ID: 18403
-- Item: High Mana Wand
-- Duration: 1800 seconds
-----------------------------------------
-- MPHEAL +4
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/high_mana_wand.lua
-- via DSP talaria.lua ENCHANTMENT pattern.
-- LSB script duration 1800.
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
        target:addStatusEffect(EFFECT_ENCHANTMENT,0,0,1800,18403);
    end
end;

-----------------------------------------
-- onEffectGain Action
-----------------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_MPHEAL, 4);
end;

-----------------------------------------
-- onEffectLose Action
-----------------------------------------

function onEffectLose(target,effect)
    target:delMod(MOD_MPHEAL, 4);
end;
