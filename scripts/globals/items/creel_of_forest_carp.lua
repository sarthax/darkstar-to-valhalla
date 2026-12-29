-----------------------------------------
-- ID: 5811
-- Item: Creel of Forest Carp
-- Dispense item 4289
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/creel_of_forest_carp.lua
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
    target:addItem(4289,math.random(6,12));
end;
