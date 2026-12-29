-----------------------------------
-- Ability: Restraint
-- Enhances weaponskill strength with each melee hit landed.
-- Obtained: Warrior Level 77
-- Recast Time: 10:00
-- Duration: 5:00
-----------------------------------
require("scripts/globals/status");

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

function onUseAbility(player,target,ability)
    player:addStatusEffect(EFFECT_RESTRAINT,0,0,300);
    return EFFECT_RESTRAINT;
end;
