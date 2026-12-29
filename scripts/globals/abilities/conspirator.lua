-----------------------------------
-- Ability: Conspirator
-- Enhances accuracy and Subtle Blow for party members within area of effect.
-- Does not affect the party member being targeted by the enemy.
-- Obtained: Thief Level 87
-- Recast Time: 5:00
-- Duration: 1:00
-- Mirrors LandSandBoat scripts/actions/abilities/conspirator.lua & job_utils/thief.lua
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onAbilityCheck(player, target, ability)
    return 0, 0;
end;

function onUseAbility(player, target, ability)
    local subtleBlow = 0;
    local accuracy = 0;
    local scale = 1;
    local mob = player:getTarget();

    if (mob ~= nil) then
        local enmityList = mob:getEnmityList();
        if (enmityList ~= nil and #enmityList > 0) then
            if (#enmityList < 6) then
                subtleBlow = 20;
                accuracy = 15;
            elseif (#enmityList < 18) then
                subtleBlow = 50;
                accuracy = 25;
            else
                subtleBlow = 50;
                accuracy = 49;
            end
        end

        if (mob:getTarget() == target) then
            scale = 0;
        end
    end

    target:addStatusEffect(EFFECT_CONSPIRATOR, subtleBlow * scale, 0, 60, 0, accuracy * scale);
    return EFFECT_CONSPIRATOR;
end;
