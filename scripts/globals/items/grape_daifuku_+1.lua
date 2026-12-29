-----------------------------------------
-- ID: 6344
-- Item: grape_daifuku+1
-- Food Effect: 60 Min, All Races
-----------------------------------------
-- HP + 30 STR + 3 VIT + 4 (Pet & Master)
-- Accuracy/Ranged Accuracy +11% (cap 85 on master, cap 110 on pet)
-- Attack/Ranged Attack +11% (cap 55 on master, cap 80 on pet)
-- Master MAB + 4 , Pet MAB + 15
-----------------------------------------
---@type TItemFood
-- Aligned to LSB ee1f794 scripts/items/grape_daifuku_+1.lua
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
    target:addStatusEffect(EFFECT_FOOD,0,0,3600,6344);
end;

-----------------------------------------
-- onEffectGain Action
-----------------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_HP, 30);
    target:addMod(MOD_STR, 3);
    target:addMod(MOD_VIT, 4);
    target:addMod(MOD_FOOD_ACCP, 11);
    target:addMod(MOD_FOOD_ACC_CAP, 85);
    target:addMod(MOD_FOOD_ATTP, 11);
    target:addMod(MOD_FOOD_ATT_CAP, 55);
    target:addMod(MOD_FOOD_RACCP, 11);
    target:addMod(MOD_FOOD_RACC_CAP, 85);
    target:addMod(MOD_FOOD_RATTP, 11);
    target:addMod(MOD_FOOD_RATT_CAP, 55);
    target:addMod(MOD_MATT, 4);
end;

-----------------------------------------
-- onEffectLose Action
-----------------------------------------

function onEffectLose(target,effect)
    target:delMod(MOD_HP, 30);
    target:delMod(MOD_STR, 3);
    target:delMod(MOD_VIT, 4);
    target:delMod(MOD_FOOD_ACCP, 11);
    target:delMod(MOD_FOOD_ACC_CAP, 85);
    target:delMod(MOD_FOOD_ATTP, 11);
    target:delMod(MOD_FOOD_ATT_CAP, 55);
    target:delMod(MOD_FOOD_RACCP, 11);
    target:delMod(MOD_FOOD_RACC_CAP, 85);
    target:delMod(MOD_FOOD_RATTP, 11);
    target:delMod(MOD_FOOD_RATT_CAP, 55);
    target:delMod(MOD_MATT, 4);
end;
