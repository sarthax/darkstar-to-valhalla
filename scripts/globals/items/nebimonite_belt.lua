-----------------------------------------
-- ID: 15300
-- Item: Nebimonite Belt
-- Dispense: Nebimonite x1
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/nebimonite_belt.lua
-- Item ID 4361 = nebimonite (sql/item_basic.sql / LSB enum).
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
    target:addItem(4361,1);
end;
