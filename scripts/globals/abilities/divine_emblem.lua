-----------------------------------
-- Ability: Divine Emblem
-- Enhances the accuracy and damage of your next divine magic spell and increases enmity.
-- Obtained: Paladin Level 78
-- Recast Time: 3:00
-- Duration: 1:00 or next Divine Magic spell
-- Mirrors LandSandBoat scripts/actions/abilities/divine_emblem.lua & job_utils/paladin.lua
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onAbilityCheck(player, target, ability)
    return 0, 0;
end;

function onUseAbility(player, target, ability)
    player:addStatusEffect(EFFECT_DIVINE_EMBLEM, 50, 0, 60);
    return EFFECT_DIVINE_EMBLEM;
end;
