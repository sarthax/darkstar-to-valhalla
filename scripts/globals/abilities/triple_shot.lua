-----------------------------------
-- Ability: Triple Shot
-- Occasionally uses three units of ammunition to deal extra damage.
-- Obtained: Corsair Level 87
-- Recast Time: 5:00
-- Duration: 1:30
-----------------------------------
require("scripts/globals/status");

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

function onUseAbility(player,target,ability)
    player:addStatusEffect(EFFECT_TRIPLE_SHOT,40,0,90);
    return EFFECT_TRIPLE_SHOT;
end;
