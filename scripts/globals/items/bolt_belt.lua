-----------------------------------------
-- ID: 15289
-- Item: Bolt Belt
-- Dispense item 17339
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/bolt_belt.lua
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
    target:addItem(17339,99);
end;
