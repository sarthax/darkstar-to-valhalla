-----------------------------------
-- Ability: Restoring Breath
-- Orders the wyvern to heal with its Healing Breath.
-- Obtained: Dragoon Level 90
-- Recast Time: 1:00
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/pets");
require("scripts/globals/msg");
-----------------------------------

function onAbilityCheck(player, target, ability)
    local pet = player:getPet();
    if (pet == nil or player:getPetID() ~= PET_WYVERN) then
        return msgBasic.REQUIRES_A_PET, 0;
    end
    return 0, 0;
end;

function onUseAbility(player, target, ability, action)
    local wyvern = player:getPet();
    if (wyvern == nil) then
        return 0;
    end

    local breathId = 624; -- healing_breath
    local lv = player:getMainLvl();
    if (lv >= 80) then
        breathId = 623; -- healing_breath_iv
    elseif (lv >= 40) then
        breathId = 626; -- healing_breath_iii
    elseif (lv >= 20) then
        breathId = 625; -- healing_breath_ii
    end

    -- Per LSB dragoon.lua:812: pick party member within 14 yalms of wyvern with largest missing HP (> 0), else master
    local healTarget = nil;
    local highestHPDiff = -1;
    local party = player:getParty();
    if (party ~= nil) then
        for _, member in pairs(party) do
            if (member ~= nil and not member:isDead() and wyvern:checkDistance(member) <= 14) then
                local hpDiff = member:getMaxHP() - member:getHP();
                if (hpDiff > highestHPDiff and hpDiff > 0) then
                    healTarget = member;
                    highestHPDiff = hpDiff;
                end
            end
        end
    end

    if (healTarget == nil) then
        healTarget = player;
    end

    wyvern:useJobAbility(breathId, healTarget);
    return 0;
end;
