-----------------------------------
-- Ability: Divine Waltz II
-- Heals party members within area of effect.
-- Obtained: Dancer Level 78
-- TP Required: 80%
-- Recast Time: 0:20
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/utils");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    if (target:getHP() == 0) then
        return msgBasic.CANNOT_ON_THAT_TARG,0;
    elseif (player:hasStatusEffect(EFFECT_SABER_DANCE)) then
        return msgBasic.UNABLE_TO_USE_JA2,0;
    elseif (player:hasStatusEffect(EFFECT_TRANCE)) then
        return 0,0;
    elseif (player:getTP() < 800) then
        return msgBasic.NOT_ENOUGH_TP,0;
    else
        local recastMod = player:getMod(MOD_WALTZ_DELAY);
        if (recastMod ~= 0) then
            local newRecast = ability:getRecast() + recastMod;
            ability:setRecast(utils.clamp(newRecast,0,newRecast));
        end
        return 0,0;
    end
end;

function onUseAbility(player,target,ability)
    if (player:getID() == target:getID() and not player:hasStatusEffect(EFFECT_TRANCE)) then
        player:delTP(800);
    end

    local vit = target:getStat(MOD_VIT);
    local chr = player:getStat(MOD_CHR);
    local cure = 0;

    if (player:getMainJob() == JOBS.DNC) then
        cure = (vit + chr) * 0.75 + 270;
    else
        cure = (vit + chr) * 0.375 + 270;
    end

    cure = math.floor(cure * (1.0 + (player:getMod(MOD_WALTZ_POTENTCY) / 100)));
    cure = cure * CURE_POWER;

    if ((target:getMaxHP() - target:getHP()) < cure) then
        cure = (target:getMaxHP() - target:getHP());
    end

    target:restoreHP(cure);
    target:wakeUp();
    player:updateEnmityFromCure(target,cure);

    return cure;
end;
