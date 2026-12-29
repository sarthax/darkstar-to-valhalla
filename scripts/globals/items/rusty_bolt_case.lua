-----------------------------------------
-- ID: 4197
-- Item: Rusty Bolt Case
-- Dispense item 17335
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/rusty_bolt_case.lua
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
    target:addItem(17335,math.random(10,20));
end;
