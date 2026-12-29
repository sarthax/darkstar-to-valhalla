-----------------------------------
-- Ability: Immanence
-- Makes it possible for your next elemental magic spell to be used in a skillchain, but not a magic burst.
-- Obtained: Scholar Level 87
-- Recast Time: Stratagem Charge
-- Duration: 1:00 or next black magic spell
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    if (player:hasStatusEffect(EFFECT_IMMANENCE)) then
        return msgBasic.EFFECT_ALREADY_ACTIVE,0;
    end
    return 0,0;
end;

function onUseAbility(player,target,ability)
    player:addStatusEffect(EFFECT_IMMANENCE,1,0,60);
    return EFFECT_IMMANENCE;
end;
