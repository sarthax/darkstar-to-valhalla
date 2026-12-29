-----------------------------------------
-- ID: 18881
-- Item: Melomane Mallet
-- Enchantment: 60Min, Costume - Mandragora (31)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/melomane_mallet.lua
-- via DSP worm_belt.lua costume pattern.
-----------------------------------------

require("scripts/globals/status");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    return target:canUseCostume();
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffect(EFFECT_COSTUME,31,0,3600);
end;
