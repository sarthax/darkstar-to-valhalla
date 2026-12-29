-----------------------------------------
-- ID: 16273
-- Item: Chocobo Pullus Torque
-- Enchantment: 60Min, Costume - Mandragora (1997)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/chocobo_pullus_torque.lua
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
    target:addStatusEffect(EFFECT_COSTUME,1997,0,3600);
end;
