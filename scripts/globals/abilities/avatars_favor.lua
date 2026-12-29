-----------------------------------
-- Ability: Avatar's Favor
-- Channels the avatar's power into a beneficial aura for nearby party members.
-- Obtained: SMN Level 55
-- Recast Time: 0:30
-- Duration: 2:00:00
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onAbilityCheck(player, target, ability)
    return 0, 0;
end;

function onUseAbility(player, target, ability)
    player:addStatusEffect(EFFECT_AVATAR_S_FAVOR, 1, 10, 7200);
end;
