-----------------------------------------
-- ID: 15862
-- Item: Enthralling Brocade Obi
-- Item Effect: CHR +10
-- Duration: 180 seconds
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/enthralling_brocade_obi.lua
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
    target:delStatusEffect(EFFECT_CHR_BOOST);
    target:addStatusEffect(EFFECT_CHR_BOOST,10,0,180);
end;
