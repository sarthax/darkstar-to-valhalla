-----------------------------------
-- Ability: Despoil
-- Steal an item from an enemy and apply a debuff.
-- Obtained: Thief Level 77
-- Recast Time: 5:00
-- Duration: Instant
--
-- Debuff pool / per-debuff power+messages from LSB ee1f794
-- scripts/globals/job_utils/thief.lua (despoilDebuffs + processDebuff).
-- Item path: getDespoilItem / DROP_DESPOIL (fallback steal list).
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/msg");
require("scripts/globals/utils");

-- Exact order from LSB thief.lua despoilDebuffs
local despoilDebuffs = {
    EFFECT_EVASION_DOWN,
    EFFECT_DEFENSE_DOWN,
    EFFECT_ACCURACY_DOWN,
    EFFECT_ATTACK_DOWN,
    EFFECT_MAGIC_ATK_DOWN,
    EFFECT_MAGIC_DEF_DOWN,
    EFFECT_SLOW,
};

-- LSB msg.basic.DESPOIL_* (data/enums/msg_basic.yaml)
local DESPOIL_ATT_DOWN  = 593;
local DESPOIL_DEF_DOWN  = 594;
local DESPOIL_MATT_DOWN = 595;
local DESPOIL_MDEF_DOWN = 596;
local DESPOIL_EVA_DOWN  = 597;
local DESPOIL_ACC_DOWN  = 598;
local DESPOIL_SLOW      = 599;
local STEAL_FAIL        = 153;

local function processDebuff(player, target, ability, debuff)
    local power = 10;

    if (debuff == EFFECT_ATTACK_DOWN) then
        ability:setMsg(DESPOIL_ATT_DOWN);
        power = 20;
    elseif (debuff == EFFECT_DEFENSE_DOWN) then
        ability:setMsg(DESPOIL_DEF_DOWN);
        power = 30;
    elseif (debuff == EFFECT_MAGIC_ATK_DOWN) then
        ability:setMsg(DESPOIL_MATT_DOWN);
    elseif (debuff == EFFECT_MAGIC_DEF_DOWN) then
        ability:setMsg(DESPOIL_MDEF_DOWN);
        power = 20;
    elseif (debuff == EFFECT_EVASION_DOWN) then
        ability:setMsg(DESPOIL_EVA_DOWN);
        power = 30;
    elseif (debuff == EFFECT_ACCURACY_DOWN) then
        ability:setMsg(DESPOIL_ACC_DOWN);
        power = 20;
    elseif (debuff == EFFECT_SLOW) then
        ability:setMsg(DESPOIL_SLOW);
        local dMND = player:getStat(MOD_MND) - target:getStat(MOD_MND);
        if (dMND >= 0) then
            power = 2 * dMND + 1500;
        else
            power = dMND + 1500;
        end
        power = utils.clamp(power, 750, 3000);
    end

    return power;
end;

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

    -- Same math as Steal. DSP has no MOD_DESPOIL; LSB uses DESPOIL mod (era gear).
    local stealMod = player:getMod(MOD_STEAL);
    local despoilChance = 50 + stealMod * 2 + thfLevel - target:getMainLvl();

    local despoiled = target:getDespoilItem();

    if (target:isMob() and math.random(100) <= despoilChance and despoiled ~= 0) then
        player:addItem(despoiled);
        target:itemDespoiled(true);

        -- Prefer item-specific debuff from despoil_effects when present.
        local debuff = player:getDespoilDebuff(despoiled);
        if (debuff == 0 or debuff == nil) then
            debuff = despoilDebuffs[math.random(#despoilDebuffs)];
        end

        local power = processDebuff(player, target, ability, debuff);
        target:addStatusEffect(debuff, power, 0, 90);
    else
        ability:setMsg(STEAL_FAIL);
        action:animation(target:getID(), 182);
    end

    return despoiled;
end;
