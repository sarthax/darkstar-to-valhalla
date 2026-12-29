-----------------------------------------
-- ID: 15453
-- Item: Lugworm Belt
-- Dispense: Lugworm x12
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/lugworm_belt.lua
-- Item ID 17395 = lugworm (sql/item_basic.sql / LSB enum).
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
    target:addItem(17395,12);
end;
