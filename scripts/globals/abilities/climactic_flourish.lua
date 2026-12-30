-----------------------------------
-- Ability: Climactic Flourish
-- Allows you to deal critical hits. Requires at least one finishing move.
-- Obtained: DNC Level 80
-- Recast Time: 00:01:30 (Flourishes III)
-- Duration: 00:01:00
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");
-----------------------------------

function onAbilityCheck(player, target, ability)
    if (player:hasStatusEffect(EFFECT_FINISHING_MOVE_1) or
        player:hasStatusEffect(EFFECT_FINISHING_MOVE_2) or
        player:hasStatusEffect(EFFECT_FINISHING_MOVE_3) or
        player:hasStatusEffect(EFFECT_FINISHING_MOVE_4) or
        player:hasStatusEffect(EFFECT_FINISHING_MOVE_5)) then
        return 0, 0;
    end
    return msgBasic.NO_FINISHINGMOVES, 0;
end;

function onUseAbility(player, target, ability)
    for move = EFFECT_FINISHING_MOVE_1, EFFECT_FINISHING_MOVE_5 do
        if (player:hasStatusEffect(move)) then
            player:delStatusEffect(move);
            player:addStatusEffect(EFFECT_CLIMACTIC_FLOURISH, 3, 0, 60);
            break;
        end
    end
end;
