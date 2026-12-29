-----------------------------------
-- Ability: Feint
-- Reduces target's evasion on your next attack.
-- Obtained: Thief Level 75
-- Recast Time: 2:00
-- Duration: 1:00
-----------------------------------
require("scripts/globals/status");

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

function onUseAbility(player,target,ability)
    local meritVal = player:getMerit(MERIT_FEINT);
    player:addStatusEffect(EFFECT_FEINT,150,0,60,0,math.max(0, meritVal - 25));
    return EFFECT_FEINT;
end;
