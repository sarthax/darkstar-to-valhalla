-----------------------------------------
-- ID: 15927
-- Item: Pinwheel Belt
-- Dispense item 17309
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/pinwheel_belt.lua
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
    target:addItem(17309,99);
end;
