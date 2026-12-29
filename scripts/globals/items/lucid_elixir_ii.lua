-----------------------------------------
-- ID: 5831
-- Item: Lucid Elixir Ii
-- Item Effect: Instantly restores 75% of HP and MP
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/lucid_elixir_ii.lua
-- (fraction 0.75) via DSP elixir.lua pattern.
-----------------------------------------

require("scripts/globals/settings");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    local mHP = target:getMaxHP();
    local cHP = target:getHP();
    local mMP = target:getMaxMP();
    local cMP = target:getMP();
    if (mHP == cHP and mMP == cMP) then
        result = 56;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addHP((target:getMaxHP()/100)*75*ITEM_POWER);
    target:addMP((target:getMaxMP()/100)*75*ITEM_POWER);
    target:messageBasic(26);
end;
