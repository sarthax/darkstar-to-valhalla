-----------------------------------------
-- ID: 18122
-- Item: Broach Lance
-- Item Effect: TP +100
-- Duration: Instant
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/broach_lance.lua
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
