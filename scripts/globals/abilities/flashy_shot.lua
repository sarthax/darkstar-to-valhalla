-----------------------------------
-- Ability: Flashy Shot
-- Next attack will generate more enmity and deal increased ranged damage.
-- Obtained: Ranger Level 75
-- Recast Time: 10:00
-- Duration: 1:00
-----------------------------------
require("scripts/globals/status");

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

function onUseAbility(player,target,ability)
    player:addStatusEffect(EFFECT_FLASHY_SHOT,1,0,60);
    return EFFECT_FLASHY_SHOT;
end;
