-----------------------------------------
-- ID: 15870
-- Item: Maharaja's Belt
-- Item Effect: AGI +10
-- Duration: 60 seconds
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/maharajas_belt.lua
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
    target:delStatusEffect(EFFECT_AGI_BOOST);
    target:addStatusEffect(EFFECT_AGI_BOOST,10,0,60);
end;
