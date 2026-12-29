-----------------------------------------
-- ID: 11861
-- Item: Hikogami Yukata
-- Dispense item 17003
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/hikogami_yukata.lua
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
    target:addItem(17003,1);
end;
