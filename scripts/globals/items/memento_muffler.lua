-----------------------------------------
-- ID: 13173
-- Item: Memento Muffler
-- Item Effect: VIT +7
-- Duration: 300 seconds
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/memento_muffler.lua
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
    target:addStatusEffect(EFFECT_VIT_BOOST,7,0,300);
end;
