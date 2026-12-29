-----------------------------------------
-- ID: 18035
-- Item: Deathbone Knife
-- Item Effect: TP +100
-- Duration: Instant
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/deathbone_knife.lua
-- via DSP regiment_kheten.lua pattern.
-----------------------------------------

require("scripts/globals/settings");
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
    target:addTP(100);
end;
