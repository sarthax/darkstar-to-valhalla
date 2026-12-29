-----------------------------------------
-- ID: 15868
-- Item: Czar's Belt
-- Item Effect: VIT +10
-- Duration: 60 seconds
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/czars_belt.lua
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
    target:delStatusEffect(EFFECT_VIT_BOOST);
    target:addStatusEffect(EFFECT_VIT_BOOST,10,0,60);
end;
