-----------------------------------------
-- ID: 15444
-- Item: Carpenter's belt
-- Enchantment: Synthesis image support
-- 2Min, All Races
-----------------------------------------
-- Enchantment: Synthesis image support
-- Duration: 2Min
-- Woodworking Skill +3
-----------------------------------------
-- Review fix: keep existing 120s duration/power; drop only undefined MOD_SKILL_* handlers.
-- Imagery effect scripts apply MOD_WOOD/MOD_SMITH/etc. from power.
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
    target:addStatusEffect(EFFECT_WOODWORKING_IMAGERY,3,0,120);
end;
