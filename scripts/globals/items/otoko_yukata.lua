-----------------------------------------
-- ID: 14532
-- Item: Otoko Yukata
-- Dispense item 5360
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/otoko_yukata.lua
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
    target:addItem(5360,99);
end;
