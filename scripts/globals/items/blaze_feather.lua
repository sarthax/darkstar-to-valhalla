-----------------------------------------
-- ID: 5257
-- Item: Blaze Feather
-- Status Effect: Blaze Spikes
-- Duration: 90 seconds
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/blaze_feather.lua
-- via DSP blaze_hose.lua pattern.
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
    target:addStatusEffect(EFFECT_BLAZE_SPIKES,10,0,90);
end;
