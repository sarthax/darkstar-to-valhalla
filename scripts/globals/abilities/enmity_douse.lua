-----------------------------------
-- Ability: Enmity Douse
-- Reduces the target's enmity towards you.
-- Obtained: BLM Level 87
-- Recast Time: 0:10:00
-----------------------------------
require("scripts/globals/status");
-----------------------------------

function onAbilityCheck(player, target, ability)
    return 0, 0;
end;

function onUseAbility(player, target, ability)
    if (target:isMob()) then
        target:setCE(player, 1);
        target:setVE(player, 0);
    end
end;
