-----------------------------------------
-- ID: 5828
-- Item: Lucid Ether Ii
-- Item Effect: Restores 500 MP
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/lucid_ether_ii.lua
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
    target:messageBasic(25,0,target:addMP(500*ITEM_POWER));
end;
