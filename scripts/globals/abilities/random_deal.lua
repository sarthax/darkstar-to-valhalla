-----------------------------------
-- Ability: Random Deal
-- Has the possibility of resetting the reuse time of a job ability for each party member within area of effect.
-- Obtained: Corsair Level 50
-- Recast Time: 20:00
-----------------------------------
require("scripts/globals/status");

function onAbilityCheck(player,target,ability)
    return 0,0;
end;

function onUseAbility(caster,target,ability,action)
    if (not caster:doRandomDeal(target)) then
        ability:setMsg(323); -- No effect
    end
    return 0;
end;
