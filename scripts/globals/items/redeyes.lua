-----------------------------------------
-- ID: 16120
-- Item: Redeyes
-- Dispense item 5441
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/redeyes.lua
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
    target:addItem(5441,99);
end;
