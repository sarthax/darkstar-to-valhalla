-----------------------------------
-- Ability: Feather Step
-- Lowers a target's critical hit evasion. If successful, grants Finishing Moves.
-- Obtained: Dancer Level 83
-- TP Required: 10%
-- Recast Time: 0:05
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/weaponskills");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    if (player:getAnimation() ~= 1) then
        return msgBasic.REQUIRES_COMBAT,0;
    elseif (player:hasStatusEffect(EFFECT_TRANCE)) then
        return 0,0;
    elseif (player:getTP() < 100) then
        return msgBasic.NOT_ENOUGH_TP,0;
    end
    return 0,0;
end;

function onUseAbility(player,target,ability,action)
    if (not player:hasStatusEffect(EFFECT_TRANCE)) then
        player:delTP(100);
    end

    local hit = 1;
    local effect = 1;
    local daze = 1;

    if (math.random() <= getHitRate(player,target,true,player:getMod(MOD_STEP_ACCURACY))) then
        hit = 5;
        local mjob = player:getMainJob();
        local presto = player:hasStatusEffect(EFFECT_PRESTO);

        if (mjob == JOBS.DNC) then
            if (target:hasStatusEffect(EFFECT_BEWILDERED_DAZE_5)) then
                local duration = target:getStatusEffect(EFFECT_BEWILDERED_DAZE_5):getDuration();
                target:delStatusEffectSilent(EFFECT_BEWILDERED_DAZE_5);
                target:addStatusEffect(EFFECT_BEWILDERED_DAZE_5,1,0,math.min(duration + 30, 120));
                daze = presto and 3 or 1;
                effect = 5;
            elseif (target:hasStatusEffect(EFFECT_BEWILDERED_DAZE_4)) then
                local duration = target:getStatusEffect(EFFECT_BEWILDERED_DAZE_4):getDuration();
                target:delStatusEffectSilent(EFFECT_BEWILDERED_DAZE_4);
                target:addStatusEffect(EFFECT_BEWILDERED_DAZE_5,1,0,math.min(duration + 30, 120));
                daze = presto and 3 or 2;
                effect = 5;
            elseif (target:hasStatusEffect(EFFECT_BEWILDERED_DAZE_3)) then
                local duration = target:getStatusEffect(EFFECT_BEWILDERED_DAZE_3):getDuration();
                target:delStatusEffectSilent(EFFECT_BEWILDERED_DAZE_3);
                if (presto) then
                    target:addStatusEffect(EFFECT_BEWILDERED_DAZE_5,1,0,math.min(duration + 30, 120));
                    daze = 3; effect = 5;
                else
                    target:addStatusEffect(EFFECT_BEWILDERED_DAZE_4,1,0,math.min(duration + 30, 120));
                    daze = 2; effect = 4;
                end
            elseif (target:hasStatusEffect(EFFECT_BEWILDERED_DAZE_2)) then
                local duration = target:getStatusEffect(EFFECT_BEWILDERED_DAZE_2):getDuration();
                target:delStatusEffectSilent(EFFECT_BEWILDERED_DAZE_2);
                if (presto) then
                    target:addStatusEffect(EFFECT_BEWILDERED_DAZE_4,1,0,math.min(duration + 30, 120));
                    daze = 3; effect = 4;
                else
                    target:addStatusEffect(EFFECT_BEWILDERED_DAZE_3,1,0,math.min(duration + 30, 120));
                    daze = 2; effect = 3;
                end
            elseif (target:hasStatusEffect(EFFECT_BEWILDERED_DAZE_1)) then
                local duration = target:getStatusEffect(EFFECT_BEWILDERED_DAZE_1):getDuration();
                target:delStatusEffectSilent(EFFECT_BEWILDERED_DAZE_1);
                if (presto) then
                    target:addStatusEffect(EFFECT_BEWILDERED_DAZE_3,1,0,math.min(duration + 30, 120));
                    daze = 3; effect = 3;
                else
                    target:addStatusEffect(EFFECT_BEWILDERED_DAZE_2,1,0,math.min(duration + 30, 120));
                    daze = 2; effect = 2;
                end
            else
                if (presto) then
                    target:addStatusEffect(EFFECT_BEWILDERED_DAZE_2,1,0,60);
                    daze = 3; effect = 2;
                else
                    target:addStatusEffect(EFFECT_BEWILDERED_DAZE_1,1,0,60);
                    daze = 2; effect = 1;
                end
            end
        else
            target:addStatusEffect(EFFECT_BEWILDERED_DAZE_1,1,0,60);
            daze = 1; effect = 1;
        end

        if (presto) then
            player:delStatusEffect(EFFECT_PRESTO);
        end

        -- Grant finishing moves
        local curFM = 0;
        if (player:hasStatusEffect(EFFECT_FINISHING_MOVE_5)) then curFM = 5; player:delStatusEffectSilent(EFFECT_FINISHING_MOVE_5);
        elseif (player:hasStatusEffect(EFFECT_FINISHING_MOVE_4)) then curFM = 4; player:delStatusEffectSilent(EFFECT_FINISHING_MOVE_4);
        elseif (player:hasStatusEffect(EFFECT_FINISHING_MOVE_3)) then curFM = 3; player:delStatusEffectSilent(EFFECT_FINISHING_MOVE_3);
        elseif (player:hasStatusEffect(EFFECT_FINISHING_MOVE_2)) then curFM = 2; player:delStatusEffectSilent(EFFECT_FINISHING_MOVE_2);
        elseif (player:hasStatusEffect(EFFECT_FINISHING_MOVE_1)) then curFM = 1; player:delStatusEffectSilent(EFFECT_FINISHING_MOVE_1);
        end
        local newFM = math.min(curFM + daze, 5);
        if (newFM >= 1) then
            player:addStatusEffect(EFFECT_FINISHING_MOVE_1 + (newFM - 1), 1, 0, 7200);
        end
    else
        ability:setMsg(msgBasic.JA_MISS);
    end

    action:animation(target:getID(), getStepAnimation(player:getWeaponSkillType(SLOT_MAIN)));
    action:speceffect(target:getID(), hit);
    return effect;
end;
