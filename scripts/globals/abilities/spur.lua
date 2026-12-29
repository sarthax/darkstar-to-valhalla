-----------------------------------
-- Ability: Spur
-- Grants Store TP bonus to your pet.
-- Obtained: Beastmaster Level 83
-- Recast Time: 3:00
-- Duration: 1:30
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    local pet = player:getPet();
    if (pet == nil) then
        return msgBasic.REQUIRES_A_PET,0;
    end
    return 0,0;
end;

function onUseAbility(player,target,ability)
    local pet = player:getPet();
    if (pet ~= nil) then
        pet:addStatusEffect(EFFECT_SPUR,20,0,90);
    end
    return EFFECT_SPUR;
end;
