-----------------------------------
-- Ability: Presto
-- Enhances the effect of your next step and grants additional finishing moves.
-- Obtained: Dancer Level 77
-- Recast Time: 0:15
-- Duration: 0:30
-----------------------------------
require("scripts/globals/status");

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

function onUseAbility(player,target,ability)
    player:addStatusEffect(EFFECT_PRESTO,19,3,30);
    return EFFECT_PRESTO;
end;
