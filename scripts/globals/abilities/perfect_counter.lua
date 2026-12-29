-----------------------------------
-- Ability: Perfect Counter
-- Allows you to counter the next attack directed at you.
-- Obtained: Monk Level 79
-- Recast Time: 1:00
-- Duration: 0:30
-----------------------------------
require("scripts/globals/status");

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

function onUseAbility(player,target,ability)
    player:addStatusEffect(EFFECT_PERFECT_COUNTER,2,0,30);
    return EFFECT_PERFECT_COUNTER;
end;
