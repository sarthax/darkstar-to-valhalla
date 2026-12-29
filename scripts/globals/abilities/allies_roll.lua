-----------------------------------
-- Ability: Allies' Roll
-- Enhances skillchain damage and accuracy for party members within area of effect.
-- Obtained: Corsair Level 89
-- Recast Time: 1:00
-- Duration: 5:00
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/ability");
require("scripts/globals/status");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    local effectID = EFFECT_ALLIES_ROLL;
    ability:setRange(ability:getRange() + player:getMod(MOD_ROLL_RANGE));
    if (player:hasStatusEffect(effectID)) then
        return msgBasic.ROLL_ALREADY_ACTIVE,0;
    elseif atMaxCorsairBusts(player) then
        return msgBasic.CANNOT_PERFORM,0;
    else
        return 0,0;
    end
end;

function onUseAbility(caster,target,ability,action)
    if (caster:getID() == target:getID()) then
        corsairSetup(caster, ability, action, EFFECT_ALLIES_ROLL, 0);
    end
    local total = caster:getLocalVar("corsairRollTotal");
    return applyRoll(caster,target,ability,action,total);
end;

function applyRoll(caster,target,ability,action,total)
    local duration = 300 + caster:getMerit(MERIT_WINNING_STREAK);
    local effectpowers = {2, 3, 20, 5, 7, 9, 11, 13, 15, 1, 25, 5};
    local effectpower = effectpowers[total];
    if (caster:getMainJob() == JOBS.COR and caster:getMainLvl() < target:getMainLvl()) then
        effectpower = effectpower * (caster:getMainLvl() / target:getMainLvl());
    elseif (caster:getSubJob() == JOBS.COR and caster:getSubLvl() < target:getMainLvl()) then
        effectpower = effectpower * (caster:getSubLvl() / target:getMainLvl());
    end
    if (target:addCorsairRoll(caster:getMainJob(), caster:getMerit(MERIT_BUST_DURATION), EFFECT_ALLIES_ROLL, effectpower, 0, duration, caster:getID(), total, MOD_SKILLCHAINBONUS) == false) then
        ability:setMsg(422);
    elseif total > 11 then
        ability:setMsg(426);
    end
    return total;
end;
