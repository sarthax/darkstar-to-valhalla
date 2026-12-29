-----------------------------------------
-- ID: 14490
-- Item: Mana Tunic
-- Item Effect: Restores 30-40 MP
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/mana_tunic.lua
-----------------------------------------

require("scripts/globals/settings");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:getMP() == target:getMaxMP()) then
        result = 56;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    local mpHeal = math.random(30,40);
    local dif = target:getMaxMP() - target:getMP();
    if (mpHeal > dif) then
        mpHeal = dif;
    end
    target:addMP(mpHeal);
    target:messageBasic(25,0,mpHeal);
end;
