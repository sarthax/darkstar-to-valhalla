-----------------------------------
-- Ability: Azure Lore
-- Enhances the effect of blue magic spells.
-- Obtained: Blue Mage Level 1
-- Recast Time: 1:00:00
-- Duration: 0:00:30
-----------------------------------
require("scripts/globals/status");

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

function onUseAbility(player,target,ability)
    player:addStatusEffect(EFFECT_AZURE_LORE,1,0,30);
    return EFFECT_AZURE_LORE;
end;
