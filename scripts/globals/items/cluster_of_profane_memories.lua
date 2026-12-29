-----------------------------------------
-- ID: 5289
-- Item: Cluster of Profane Memories
-- Dispense item 1609
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/cluster_of_profane_memories.lua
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
    target:addItem(1609,12);
end;
