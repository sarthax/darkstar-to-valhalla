-----------------------------------
-- Ability: Killer Instinct
-- Grants your pet's Killer Effect to party members within area of effect.
-- Obtained: Beastmaster Level 75
-- Recast Time: 5:00
-- Duration: 3:00 (+10s per merit past 1)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    local pet = player:getPet();
    if (pet == nil or (not player:isJugPet() and pet:getObjType() ~= TYPE_MOB)) then
        return msgBasic.REQUIRES_A_PET,0;
    end
    return 0,0;
end;

function onUseAbility(player,target,ability)
    local pet = player:getPet();
    if (pet == nil) then
        return 0;
    end
    local petSystem = pet:getSystem();
    local power = 10;
    local duration = 180 + (player:getMerit(MERIT_KILLER_INSTINCT) - 10);
    target:addStatusEffect(EFFECT_KILLER_INSTINCT,power,0,duration,0,petSystem);
    return EFFECT_KILLER_INSTINCT;
end;
