-----------------------------------
-- Area: Beaucedine Glacier [S]
--    NM: Becut
-- Shock Spikes, Enblizzard, Moribund Hack
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/wotg_lottery");

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
    mob:setMobMod(MOBMOD_AUTO_SPIKES, 1);
    mob:addStatusEffect(EFFECT_SHOCK_SPIKES, 50, 0, 0);
    mob:getStatusEffect(EFFECT_SHOCK_SPIKES):setFlag(32);
end;

function onAdditionalEffect(mob, target, damage)
    local power = math.random(20, 40);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    power = addBonusesAbility(mob, ELE_ICE, target, power, params);
    power = power * applyResistanceAddEffect(mob, target, ELE_ICE, 0);
    power = adjustForTarget(target, power, ELE_ICE);
    power = finalMagicNonSpellAdjustments(mob, target, ELE_ICE, power);

    local message = msgBasic.ADD_EFFECT_DMG;
    if (power < 0) then
        message = msgBasic.ADD_EFFECT_HEAL;
    end

    return SUBEFFECT_ICE_DAMAGE, message, power;
end;

function onSpikesDamage(mob, target, damage)
    local INT_diff = mob:getStat(MOD_INT) - target:getStat(MOD_INT);
    if (INT_diff > 20) then
        INT_diff = 20 + ((INT_diff - 20) * 0.5);
    end

    local dmg = (damage + INT_diff) * 0.5;
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_THUNDER, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_THUNDER, 0);
    dmg = adjustForTarget(target, dmg, ELE_THUNDER);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_THUNDER, dmg);
    if (dmg < 0) then
        dmg = 0;
    end

    return SUBEFFECT_SHOCK_SPIKES, 44, dmg;
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
