-----------------------------------
-- Ability: Bounty Shot
-- Increases the rate at which the target yields treasure.
-- Obtained: Ranger Level 87
-- Recast Time: 1:00
-- Duration: Instant (sets mob TH level)
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onAbilityCheck
-----------------------------------

function onAbilityCheck(player,target,ability)
    if (not target:isMob()) then
        return msgBasic.CANNOT_ATTACK_TARGET,0;
    end

    local ranged = player:getWeaponSkillType(SLOT_RANGED);
    local ammo = player:getWeaponSkillType(SLOT_AMMO);
    if ((ranged == SKILL_MRK and ammo == SKILL_MRK) or (ranged == SKILL_ARC and ammo == SKILL_ARC)) then
        return 0,0;
    end

    return msgBasic.NO_RANGED_WEAPON,0;
end;

-----------------------------------
-- onUseAbility
-----------------------------------

function onUseAbility(player,target,ability,action)
    player:removeAmmo();
    target:updateClaim(player);

    local mobTH = target:getTHlevel();
    local bountyTH = 2;
    local playerTH = player:getMod(MOD_TREASURE_HUNTER);

    -- Bring mob up to player's TH (capped at 4) before applying Bounty Shot floor.
    if (mobTH < 4 and playerTH > mobTH) then
        local newTH = playerTH;
        if (newTH > 4) then
            newTH = 4;
        end
        target:setTHlevel(newTH);
        mobTH = newTH;
    end

    if (bountyTH > mobTH) then
        target:setTHlevel(bountyTH);
        ability:setMsg(603); -- Treasure Hunter effectiveness increases
        return bountyTH;
    end

    ability:setMsg(msgBasic.NO_EFFECT);
    return 0;
end;
