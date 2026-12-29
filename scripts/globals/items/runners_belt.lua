-----------------------------------------
-- ID: 15865
-- Item: Runner's Belt
-- Item Effect: DEX +3
-- Duration: 60 seconds
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/runners_belt.lua
-- via DSP samsonian_belt.lua pattern (no hasEquipped/sourceType in this core).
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
    target:delStatusEffect(EFFECT_DEX_BOOST);
    target:addStatusEffect(EFFECT_DEX_BOOST,3,0,60);
end;
