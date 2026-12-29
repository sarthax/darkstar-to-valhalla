-----------------------------------------
-- ID: 15861
-- Item: Deductive Brocade Obi
-- Item Effect: MND +10
-- Duration: 180 seconds
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/deductive_brocade_obi.lua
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
    target:delStatusEffect(EFFECT_MND_BOOST);
    target:addStatusEffect(EFFECT_MND_BOOST,10,0,180);
end;
