-----------------------------------------
-- ID: 15867
-- Item: Sultan's Belt
-- Item Effect: STR +10
-- Duration: 60 seconds
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/sultans_belt.lua
-- via DSP samsonian_belt.lua pattern.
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
    target:delStatusEffect(EFFECT_STR_BOOST);
    target:addStatusEffect(EFFECT_STR_BOOST,10,0,60);
end;
