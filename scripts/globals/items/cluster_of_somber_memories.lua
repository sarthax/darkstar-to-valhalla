-----------------------------------------
-- ID: 5291
-- Item: Cluster of Somber Memories
-- Dispense item 1611
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/cluster_of_somber_memories.lua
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
    target:addItem(1611,12);
end;
