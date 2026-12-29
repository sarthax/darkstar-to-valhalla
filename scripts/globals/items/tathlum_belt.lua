-----------------------------------------
-- ID: 15296
-- Item: Tathlum Belt
-- Dispense item 17298
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/tathlum_belt.lua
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
    target:addItem(17298,8);
end;
