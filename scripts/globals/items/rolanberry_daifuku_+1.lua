-----------------------------------------
-- ID: 6340
-- Item: rolanberry_daifuku_+1
-- Food Effect: 60 Min, All Races
-----------------------------------------
-- HP +30
-- DEX +3
-- VIT +4
-- Accuracy +11% (cap 85)
-- Ranged Accuracy +11% (cap 85)
-- Magic Accuracy +55
-- Pet:
-- HP +30
-- DEX +3
-- VIT +4
-- Accuracy +11% (cap 110)
-- Ranged Accuracy +11% (cap 110)
-- Magic Accuracy +80
-- https://www.bg-wiki.com/bg/Rolan._Daifuku_%2B1
-----------------------------------------
---@type TItemFood
-- Aligned to LSB ee1f794 scripts/items/rolanberry_daifuku_+1.lua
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
    target:addStatusEffect(EFFECT_FOOD,0,0,3600,6340);
end;

-----------------------------------------
-- onEffectGain Action
-----------------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_HP, 30);
    target:addMod(MOD_DEX, 3);
    target:addMod(MOD_VIT, 4);
    target:addMod(MOD_FOOD_ACCP, 11);
    target:addMod(MOD_FOOD_ACC_CAP, 85);
    target:addMod(MOD_FOOD_RACCP, 11);
    target:addMod(MOD_FOOD_RACC_CAP, 85);
    target:addMod(MOD_MACC, 55);
end;

-----------------------------------------
-- onEffectLose Action
-----------------------------------------

function onEffectLose(target,effect)
    target:delMod(MOD_HP, 30);
    target:delMod(MOD_DEX, 3);
    target:delMod(MOD_VIT, 4);
    target:delMod(MOD_FOOD_ACCP, 11);
    target:delMod(MOD_FOOD_ACC_CAP, 85);
    target:delMod(MOD_FOOD_RACCP, 11);
    target:delMod(MOD_FOOD_RACC_CAP, 85);
    target:delMod(MOD_MACC, 55);
end;
