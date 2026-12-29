-----------------------------------------
-- ID: 5826
-- Item: Lucid Potion Iii
-- Item Effect: Restores 2000 HP
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/lucid_potion_iii.lua
-----------------------------------------

require("scripts/globals/settings");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    local m = target:getMaxHP();
    local c = target:getHP();
    if (m == c) then
        result = 56;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:messageBasic(24,0,target:addHP(2000*ITEM_POWER));
end;
