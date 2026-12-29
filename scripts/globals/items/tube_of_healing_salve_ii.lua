-----------------------------------------
-- ID: 5836
-- Item: Tube of Healing Salve II
-- Item Effect: Instantly restores 100% of pet HP
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/tube_of_healing_salve_ii.lua
-----------------------------------------

require("scripts/globals/settings");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:hasPet() == false) then
        result = 215;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    local pet = target:getPet();
    local totalHP = pet:getMaxHP();
    pet:addHP(totalHP);
    pet:messageBasic(24,0,totalHP);
end;
