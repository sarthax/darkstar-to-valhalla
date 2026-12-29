-----------------------------------
-- Ability: Mana Cede
-- Channels your MP into TP for avatars and elementals.
-- Obtained: Summoner Level 87
-- Recast Time: 5:00
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onAbilityCheck(player,target,ability)
    local pet = player:getPet();
    if (pet == nil) then
        return msgBasic.REQUIRES_A_PET,0;
    elseif (pet:getTP() >= 3000 or player:getMP() < 100) then
        return msgBasic.UNABLE_TO_USE_JA,0;
    end
    return 0,0;
end;

function onUseAbility(player,target,ability)
    local pet = player:getPet();
    if (pet ~= nil) then
        player:delMP(100);
        pet:addTP(1000);
    end
    return 0;
end;
