-----------------------------------------
-- ID: 6339
-- Item: rolanberry_daifuku
-- Food Effect: 30 Min, All Races
-----------------------------------------
-- HP +20
-- DEX +2
-- VIT +3
-- Accuracy +10% (cap 80)
-- Ranged Accuracy +10% (cap 80)
-- Magic Accuracy +50
-- Pet:
-- HP +20
-- DEX +2
-- VIT +3
-- Accuracy +10% (cap 105)
-- Ranged Accuracy +10% (cap 105)
-- Magic Accuracy +75
-- https://www.bg-wiki.com/bg/Rolan._Daifuku
-----------------------------------------
---@type TItemFood
-- Aligned to LSB ee1f794 scripts/items/rolanberry_daifuku.lua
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
    target:addStatusEffect(EFFECT_FOOD,0,0,1800,6339);
end;

-----------------------------------------
-- onEffectGain Action
-----------------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_HP, 20);
    target:addMod(MOD_DEX, 2);
    target:addMod(MOD_VIT, 3);
    target:addMod(MOD_FOOD_ACCP, 10);
    target:addMod(MOD_FOOD_ACC_CAP, 80);
    target:addMod(MOD_FOOD_RACCP, 10);
    target:addMod(MOD_FOOD_RACC_CAP, 80);
    target:addMod(MOD_MACC, 50);
end;

-----------------------------------------
-- onEffectLose Action
-----------------------------------------

function onEffectLose(target,effect)
    target:delMod(MOD_HP, 20);
    target:delMod(MOD_DEX, 2);
    target:delMod(MOD_VIT, 3);
    target:delMod(MOD_FOOD_ACCP, 10);
    target:delMod(MOD_FOOD_ACC_CAP, 80);
    target:delMod(MOD_FOOD_RACCP, 10);
    target:delMod(MOD_FOOD_RACC_CAP, 80);
    target:delMod(MOD_MACC, 50);
end;
