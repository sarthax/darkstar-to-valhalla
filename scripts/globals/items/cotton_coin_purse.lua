-----------------------------------------
-- ID: 5735
-- Item: Cotton Coin Purse
-- Dispense item 2488
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/cotton_coin_purse.lua
-- Dispense id from LSB scripts/enum/item.lua + sql/item_basic.sql.
-----------------------------------------

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:getFreeSlotsCount() == 0) then
        result = 308;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addItem(2488,math.random(5,20));
end;
