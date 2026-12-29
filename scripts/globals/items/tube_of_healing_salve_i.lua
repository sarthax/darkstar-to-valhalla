-----------------------------------------
-- ID: 5835
-- Item: Tube of Healing Salve I
-- Item Effect: Instantly restores 50% of pet HP
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/tube_of_healing_salve_i.lua
-- via DSP bottle_of_dawn_mulsum.lua pet pattern.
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
    if pet == nil then return end
    local totalHP = (pet:getMaxHP()/100)*50;
    pet:addHP(totalHP);
    pet:messageBasic(24,0,totalHP);
end;
