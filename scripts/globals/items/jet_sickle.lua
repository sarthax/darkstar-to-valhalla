-----------------------------------------
-- ID: 18945
-- Item: Jet Sickle
-- Item Effect: TP +100
-- Duration: Instant
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/jet_sickle.lua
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
