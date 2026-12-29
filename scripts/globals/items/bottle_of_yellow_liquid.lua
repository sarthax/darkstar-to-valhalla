-----------------------------------------
-- ID: 5264
-- Item: Bottle of Yellow Liquid
-- Food Effect: 30Sec, All Races
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/bottle_of_yellow_liquid.lua
-- (no mods; Mammet-targeting TODO left as in LSB).
-----------------------------------------

require("scripts/globals/status");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:hasStatusEffect(EFFECT_FOOD) == true or target:hasStatusEffect(EFFECT_FIELD_SUPPORT_FOOD) == true) then
        result = 246;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffect(EFFECT_FOOD,0,0,30,5264);
end;
