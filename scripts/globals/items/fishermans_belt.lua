-----------------------------------------
-- ID: 15452
-- Item: Fisherman's Belt
-- Enchantment: Fishing image support
-- Duration: 120 Min
-- Fishing Skill +2
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/fishermans_belt.lua
-----------------------------------------

require("scripts/globals/status");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:hasStatusEffect(EFFECT_FISHING_IMAGERY) == true) then
        result = 235;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffect(EFFECT_FISHING_IMAGERY,2,0,7200);
end;
