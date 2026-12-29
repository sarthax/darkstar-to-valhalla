-----------------------------------------
-- ID: 15880
-- Item: Key Ring Belt
-- Dispense item 1115
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/key_ring_belt.lua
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
    target:addItem(1115,1);
end;
