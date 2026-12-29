-----------------------------------------
-- ID: 5829
-- Item: Lucid Ether Iii
-- Item Effect: Restores 1000 MP
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/lucid_ether_iii.lua
-----------------------------------------

require("scripts/globals/settings");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    local m = target:getMaxMP();
    local c = target:getMP();
    if (m == c) then
        result = 56;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:messageBasic(25,0,target:addMP(1000*ITEM_POWER));
end;
