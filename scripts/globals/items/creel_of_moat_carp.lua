-----------------------------------------
-- ID: 5810
-- Item: Creel of Moat Carp
-- Dispense item 4401
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/creel_of_moat_carp.lua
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
    target:addItem(4401,math.random(6,12));
end;
