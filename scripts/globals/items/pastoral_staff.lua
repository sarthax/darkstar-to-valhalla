-----------------------------------------
-- ID: 18591
-- Item: Pastoral Staff
-- Item Effect: TP +1000
-- Duration: Instant
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/pastoral_staff.lua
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
    target:addTP(1000);
end;
