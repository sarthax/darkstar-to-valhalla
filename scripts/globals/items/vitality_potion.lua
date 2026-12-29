-----------------------------------------
-- ID: 4203
-- Item: Vitality Potion
-- Item Effect: Vitality 7
-- Duration: 3 Min
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/vitality_potion.lua
-- (VIT_BOOST power 7, MEDICINE 900s) via DSP strength_potion.lua pattern.
-----------------------------------------

require("scripts/globals/status");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:hasStatusEffect(EFFECT_MEDICINE)) then
        result = 111;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffect(EFFECT_VIT_BOOST,7,0,180);
    target:addStatusEffect(EFFECT_MEDICINE,0,0,900);
end;
