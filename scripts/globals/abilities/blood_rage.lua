-----------------------------------
-- Ability: Blood Rage
-- Enhances critical hit rate for party members within area of effect.
-- Obtained: Warrior Level 87
-- Recast Time: 5:00
-- Duration: 0:30
-- Mirrors LandSandBoat scripts/actions/abilities/blood_rage.lua & job_utils/warrior.lua
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");
-----------------------------------

function onAbilityCheck(player, target, ability)
    return 0, 0;
end;

function onUseAbility(player, target, ability)
    local power = 20;
    local duration = 30;
    target:addStatusEffect(EFFECT_BLOOD_RAGE, power, 0, duration);
    if (player:getID() ~= target:getID()) then
        ability:setMsg(MSG_JA_GAIN_EFFECT);
    end
    return EFFECT_BLOOD_RAGE;
end;
