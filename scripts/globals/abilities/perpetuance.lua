-----------------------------------
-- Ability: Perpetuance
-- Increases the enhancement effect duration of your next white magic spell.
-- Obtained: Scholar Level 87
-- Recast Time: Stratagem Charge
-- Duration: 1:00 or next white enhancing magic spell
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    if (player:hasStatusEffect(EFFECT_PERPETUANCE)) then
        return msgBasic.EFFECT_ALREADY_ACTIVE,0;
    end
    return 0,0;
end;

function onUseAbility(player,target,ability)
    player:addStatusEffect(EFFECT_PERPETUANCE,1,0,60);
    return EFFECT_PERPETUANCE;
end;
