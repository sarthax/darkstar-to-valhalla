-----------------------------------
-- Ability: Cover
-- Allows you to protect party members by placing yourself between them and the enemy.
-- Obtained: Paladin Level 35
-- Recast Time: 3:00
-- Duration: 0:15 - 0:30 (+merits/gear)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/utils");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    if (target == nil or target:getID() == player:getID() or not target:isPC()) then
        return msgBasic.CANNOT_PERFORM_TARG,0;
    end
    return 0,0;
end;

function onUseAbility(player,target,ability)
    local baseDuration = 15;
    local bonusTime = utils.clamp(math.floor((player:getStat(MOD_VIT) + player:getStat(MOD_MND) - target:getStat(MOD_VIT) * 2) / 4), 0, 15);
    local duration = baseDuration + bonusTime + player:getMerit(MERIT_COVER_EFFECT_LENGTH);
    player:addStatusEffect(EFFECT_COVER,0,0,duration);
    player:setLocalVar("COVER_ABILITY_TARGET", target:getID());
    return EFFECT_COVER;
end;
