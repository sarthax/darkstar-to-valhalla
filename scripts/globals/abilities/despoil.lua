-----------------------------------
-- Ability: Despoil
-- Steal an item from an enemy and apply a debuff.
-- Obtained: Thief Level 77
-- Recast Time: 5:00
-- Duration: Instant
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");

local despoilDebuffs = {
    EFFECT_ATTACK_DOWN,
    EFFECT_DEFENSE_DOWN,
    EFFECT_MAGIC_ATK_DOWN,
    EFFECT_MAGIC_DEF_DOWN,
    EFFECT_EVASION_DOWN,
    EFFECT_ACCURACY_DOWN,
};

-----------------------------------
-- onAbilityCheck
-----------------------------------

function onAbilityCheck(player,target,ability)
    if (player:getFreeSlotsCount() == 0) then
        return msgBasic.FULL_INVENTORY,0;
    else
        return 0,0;
    end
end;

-----------------------------------
-- onUseAbility
-----------------------------------

function onUseAbility(player,target,ability,action)
    local thfLevel;
    if (player:getMainJob() == JOBS.THF) then
        thfLevel = player:getMainLvl();
    else
        thfLevel = player:getSubLvl();
    end

    -- Same chance math as Steal (DSP has no MOD_DESPOIL).
    local stealMod = player:getMod(MOD_STEAL);
    local despoilChance = 50 + stealMod * 2 + thfLevel - target:getMainLvl();

    local stolen = target:getStealItem();
    if (target:isMob() and math.random(100) < despoilChance and stolen ~= 0) then
        player:addItem(stolen);
        target:itemStolen();
        ability:setMsg(125);

        local debuff = despoilDebuffs[math.random(#despoilDebuffs)];
        target:addStatusEffect(debuff,10,0,90);
    else
        ability:setMsg(153);
        action:animation(target:getID(), 182);
    end

    return stolen;
end;
