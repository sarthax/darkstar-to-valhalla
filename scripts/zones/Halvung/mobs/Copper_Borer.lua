-----------------------------------
-- Area: Halvung
--   NM: Copper Borer
-- Ported from LSB ee1f794
-- Skipped: xi.hunts
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMobMod(MOBMOD_AUTO_SPIKES, mob:getShortID());
    mob:addStatusEffect(EFFECT_BLAZE_SPIKES, 36, 0, 0);
    mob:getStatusEffect(EFFECT_BLAZE_SPIKES):setFlag(32);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local dmg = math.floor(damage / 2);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_FIRE, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_FIRE, 0);
    dmg = adjustForTarget(target, dmg, ELE_FIRE);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_FIRE, dmg);
    if (dmg < 0) then
        dmg = 0;
    end
    return SUBEFFECT_FIRE_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

-----------------------------------
-- onSpikesDamage
-----------------------------------

function onSpikesDamage(mob, target, damage)
    local INT_diff = mob:getStat(MOD_INT) - target:getStat(MOD_INT);
    if (INT_diff > 20) then
        INT_diff = 20 + ((INT_diff - 20) * 0.5);
    end
    local dmg = ((damage + INT_diff) * 0.5);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_FIRE, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_FIRE, 0);
    dmg = adjustForTarget(target, dmg, ELE_FIRE);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_FIRE, dmg);
    if (dmg < 0) then
        dmg = 0;
    end
    return SUBEFFECT_BLAZE_SPIKES, 44, dmg;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
