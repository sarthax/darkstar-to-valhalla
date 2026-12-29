-----------------------------------
-- Ability: Mana Wall
-- Allows you to take damage with your MP (-50% damage taken).
-- Obtained: Black Mage Level 76
-- Recast Time: 10:00
-- Duration: 5:00
-----------------------------------
require("scripts/globals/status");

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

function onUseAbility(player,target,ability)
    player:addStatusEffect(EFFECT_MANA_WALL,1,0,300);
    return EFFECT_MANA_WALL;
end;
