-----------------------------------
-- Ability: Sic
-- Commands the charmed Pet to make a random special attack.
-- Obtained: Beastmaster Level 25
-- Recast Time: 2 minutes
-- Duration: N/A
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onAbilityCheck
-----------------------------------

function onAbilityCheck(player,target,ability)
    local pet = player:getPet();
    if (pet == nil) then
        return msgBasic.REQUIRES_A_PET,0;
    else
        if (pet:getHP() == 0) then
            return msgBasic.UNABLE_TO_USE_JA,0;
        elseif (pet:getTarget() == nil) then
            return msgBasic.PET_CANNOT_DO_ACTION,0;
        elseif (not pet:hasTPMoves()) then
            return msgBasic.UNABLE_TO_USE_JA,0;
        else
            return 0,0;
        end
    end
end;

-----------------------------------
-- onUseAbility
-----------------------------------

function onUseAbility(player,target,ability)
    local pet = player:getPet();
    if (pet == nil) then
        return;
    end

    local function doSic(mob)
        if mob:getTP() >= 1000 then
            mob:useMobAbility()
        elseif mob:hasSpellList() then
            mob:castSpell()
        else
            mob:queue(0,doSic)
        end

    end

    pet:queue(0, doSic)
end;
