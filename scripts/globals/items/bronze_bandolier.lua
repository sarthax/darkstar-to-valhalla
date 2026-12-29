-----------------------------------------
-- ID: 15926
-- Item: Bronze Bandolier
-- Dispense item 17343
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/bronze_bandolier.lua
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
    target:addItem(17343,99);
end;
