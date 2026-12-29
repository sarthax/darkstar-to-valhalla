-----------------------------------------
-- ID: 5354
-- Item: Flask of Walahra Water
-- Item Effect: Restores 5% of maximum HP and MP
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/flask_of_walahra_water.lua
-- via DSP elixir.lua pattern (self-only).
-----------------------------------------

require("scripts/globals/settings");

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
    target:addHP((target:getMaxHP()/100)*5);
    target:addMP((target:getMaxMP()/100)*5);
    target:messageBasic(26);
end;
