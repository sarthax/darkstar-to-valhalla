-----------------------------------
-- Shared on-hit effects for the WotG [S] hunt NMs
-- Chances and durations follow LandSandBoat
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

local function levelAdjustedChance(mob, target, chance)
    local diff = target:getMainLvl() - mob:getMainLvl();
    if (diff > 0) then
        chance = utils.clamp(chance - 5 * diff, 5, 95);
    end
    return chance;
end;

-- returns the three values onAdditionalEffect expects
function wotgAddStatus(mob, target, chance, effect, element, subEffect, power, tick, duration)
    if (math.random(1, 100) > levelAdjustedChance(mob, target, chance) or target:hasStatusEffect(effect)) then
        return 0, 0, 0;
    end

    local resist = applyResistanceAddEffect(mob, target, element, 0);
    if (resist < 0.5) then
        return 0, 0, 0;
    end

    target:addStatusEffect(effect, power, tick, duration * resist);
    return subEffect, msgBasic.ADD_EFFECT_STATUS, effect;
end;

local function magicDamage(mob, target, damage, element)
    local params = { bonusmab = 0, includemab = false };
    damage = addBonusesAbility(mob, element, target, damage, params);
    damage = damage * applyResistanceAddEffect(mob, target, element, 0);
    damage = adjustForTarget(target, damage, element);
    return finalMagicNonSpellAdjustments(mob, target, element, damage);
end;

-- magical damage on every melee hit
function wotgAddDamage(mob, target, damage, element, subEffect)
    local dmg = magicDamage(mob, target, math.floor(damage), element);
    if (dmg < 0) then
        return subEffect, msgBasic.ADD_EFFECT_HEAL, -dmg;
    end
    return subEffect, msgBasic.ADD_EFFECT_DMG, dmg;
end;

function wotgHpDrain(mob, target, damage)
    if (math.random(1, 100) > levelAdjustedChance(mob, target, 10)) then
        return 0, 0, 0;
    end

    local dInt = mob:getStat(MOD_INT) - target:getStat(MOD_INT);
    if (dInt > 20) then
        dInt = 20 + (dInt - 20) / 2;
    end

    local power = math.max(dInt, 0) + target:getMainLvl() - mob:getMainLvl() + damage / 2;
    power = magicDamage(mob, target, math.floor(power), ELE_DARK);
    if (power <= 0) then
        return 0, 0, 0;
    end

    return SUBEFFECT_HP_DRAIN, msgBasic.ADD_EFFECT_HP_DRAIN, mob:addHP(power);
end;
