-----------------------------------------
-- ID: 15444
-- Item: Carpenter's Belt
-- Enchantment: Synthesis image support
-- Duration: 8 Min
-- Skill +3 (via imagery power; applied by effects/woodworking_imagery.lua)
-----------------------------------------
-- Sourced from LSB ee1f794 scripts/items/carpenters_belt.lua
-- (imagery power 3, duration 480). Removed undefined MOD_SKILL_* calls;
-- imagery effect scripts apply MOD_WOOD/MOD_SMITH/etc. from power.
-----------------------------------------

require("scripts/globals/status");

-----------------------------------------
-- OnItemCheck
-----------------------------------------

function onItemCheck(target)
    local result = 0;
    if (target:hasStatusEffect(EFFECT_WOODWORKING_IMAGERY) == true) then
        result = 236;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffect(EFFECT_WOODWORKING_IMAGERY,3,0,480);
end;
