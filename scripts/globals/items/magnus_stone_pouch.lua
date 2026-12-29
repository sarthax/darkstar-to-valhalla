-----------------------------------------
-- ID: 5443
-- Item: Magnus Stone Pouch
-- Dispense item 19262
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/magnus_stone_pouch.lua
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
    target:addItem(19262,99);
end;
