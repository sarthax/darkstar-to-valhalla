-----------------------------------
--
--    EFFECT_KILLER_INSTINCT
--
-----------------------------------
require("scripts/globals/status");

local systemKillerMap =
{
    [SYSTEM_AMORPH]   = MOD_BIRD_KILLER,
    [SYSTEM_AQUAN]    = MOD_AMORPH_KILLER,
    [SYSTEM_BEAST]    = MOD_LIZARD_KILLER,
    [SYSTEM_BIRD]     = MOD_AQUAN_KILLER,
    [SYSTEM_LIZARD]   = MOD_VERMIN_KILLER,
    [SYSTEM_PLANTOID] = MOD_BEAST_KILLER,
    [SYSTEM_VERMIN]   = MOD_PLANTOID_KILLER,
};

function onEffectGain(target,effect)
    local mod = systemKillerMap[effect:getSubPower()];
    if (mod ~= nil) then
        target:addMod(mod, effect:getPower());
    end
end;

function onEffectTick(target,effect)
end;

function onEffectLose(target,effect)
    local mod = systemKillerMap[effect:getSubPower()];
    if (mod ~= nil) then
        target:delMod(mod, effect:getPower());
    end
end;
