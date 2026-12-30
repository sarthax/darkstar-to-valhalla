-----------------------------------------
-- Ultimate Terror (Diabolos)
-- AoE absorb attributes (random 2–6 stats).
-----------------------------------------

require("scripts/globals/monstertpmoves");
require("scripts/globals/status");
require("scripts/globals/msg");

local attributesDown = {
    EFFECT_STR_DOWN,
    EFFECT_DEX_DOWN,
    EFFECT_VIT_DOWN,
    EFFECT_AGI_DOWN,
    EFFECT_MND_DOWN,
    EFFECT_INT_DOWN,
    EFFECT_CHR_DOWN,
};

-----------------------------------------
-- onAbilityCheck
-----------------------------------------

function onAbilityCheck(player, target, ability)
    return 0,0;
end;

-----------------------------------------
-- onPetAbility
-----------------------------------------

function onPetAbility(target, pet, skill)
    local numToDrain = math.random(2, 6);
    local drained = 0;

    -- Shuffle a working copy
    local pool = {};
    for i = 1, #attributesDown do
        pool[i] = attributesDown[i];
    end
    for i = #pool, 2, -1 do
        local j = math.random(i);
        pool[i], pool[j] = pool[j], pool[i];
    end

    for i = 1, numToDrain do
        local result = MobDrainAttribute(pet, target, pool[i], 15, 0, 60);
        if (result == msgBasic.ATTR_DRAINED) then
            drained = drained + 1;
        end
    end

    if (drained > 0) then
        skill:setMsg(msgBasic.ATTR_DRAINED);
    else
        skill:setMsg(msgBasic.NO_EFFECT);
    end

    return drained;
end;
