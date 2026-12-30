-----------------------------------
--
-- EFFECT_BEWILDERED_DAZE_1..5
-- Mirrors LandSandBoat bewildered_daze_1..5.lua:
-- Lowers target critical hit evasion (-5/-7/-9/-11/-13),
-- represented in DSP as +MOD_ENEMYCRITRATE.
--
-----------------------------------
require("scripts/globals/status");
-----------------------------------

local dazePower =
{
    [EFFECT_BEWILDERED_DAZE_1] = 5,
    [EFFECT_BEWILDERED_DAZE_2] = 7,
    [EFFECT_BEWILDERED_DAZE_3] = 9,
    [EFFECT_BEWILDERED_DAZE_4] = 11,
    [EFFECT_BEWILDERED_DAZE_5] = 13,
};

local function getCritBonus(effect)
    local bonus = dazePower[effect:getType()];
    if (bonus ~= nil) then
        return bonus;
    end
    return effect:getPower();
end

function onEffectGain(target, effect)
    target:addMod(MOD_ENEMYCRITRATE, getCritBonus(effect));
end;

function onEffectTick(target, effect)
end;

function onEffectLose(target, effect)
    target:delMod(MOD_ENEMYCRITRATE, getCritBonus(effect));
end;
