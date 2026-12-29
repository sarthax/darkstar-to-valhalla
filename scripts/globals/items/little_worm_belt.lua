-----------------------------------------
-- ID: 15454
-- Item: Little Worm Belt
-- Dispense: Little Worm x12
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/little_worm_belt.lua
-- Item ID 17396 = little_worm (sql/item_basic.sql / LSB enum).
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
    target:addItem(17396,12);
end;
