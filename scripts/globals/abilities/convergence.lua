-----------------------------------
-- Ability: Convergence
-- Increases the power of your next magical blue magic spell. Limits area of effect to single target.
-- Obtained: Blue Mage Level 75
-- Recast Time: 10:00
-- Duration: 1:00, or until the next eligible blue magic spell is cast.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    if (player:hasStatusEffect(EFFECT_CONVERGENCE)) then
        return msgBasic.EFFECT_ALREADY_ACTIVE,0;
    end
    return 0,0;
end;

function onUseAbility(player,target,ability)
    local power = player:getMerit(MERIT_CONVERGENCE);
    if (power < 5) then
        power = 5;
    end
    player:addStatusEffect(EFFECT_CONVERGENCE,power,0,60);
    return EFFECT_CONVERGENCE;
end;
