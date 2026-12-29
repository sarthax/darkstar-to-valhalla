-----------------------------------------
-- ID: 15869
-- Item: Pendragon's Belt
-- Item Effect: DEX +10
-- Duration: 60 seconds
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/pendragons_belt.lua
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
    target:delStatusEffect(EFFECT_DEX_BOOST);
    target:addStatusEffect(EFFECT_DEX_BOOST,10,0,60);
end;
