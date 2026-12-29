-----------------------------------
-- Ability: Tactical Switch
-- Swaps TP of master and automaton.
-- Obtained: Puppetmaster Level 79
-- Recast Time: 3:00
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
        local masterTP = player:getTP();
        local petTP = pet:getTP();
        player:setTP(petTP);
        pet:setTP(masterTP);
    end
    return 0;
end;
