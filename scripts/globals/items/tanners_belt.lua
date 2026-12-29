-----------------------------------------
-- ID: 15448
-- Item: Tanner's belt
-- Enchantment: Synthesis image support
-- 2Min, All Races
-----------------------------------------
-- Enchantment: Synthesis image support
-- Duration: 2Min
-- Leathercraft Skill +3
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
    if (target:hasStatusEffect(EFFECT_LEATHERCRAFT_IMAGERY) == true) then
        result = 240;
    end
    return result;
end;

-----------------------------------------
-- OnItemUse
-----------------------------------------

function onItemUse(target)
    target:addStatusEffect(EFFECT_LEATHERCRAFT_IMAGERY,3,0,120);
end;
