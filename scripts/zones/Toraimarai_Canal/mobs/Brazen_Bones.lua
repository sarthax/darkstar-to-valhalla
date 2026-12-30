-----------------------------------
-- Area: Toraimarai Canal
--   NM: Brazen Bones
-- Ported from LSB ee1f794
-- Skipped: xi.hunts; shared pool Doom_Soldier (no cmbDmgMult edit)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_AUTO_SPIKES, mob:getShortID());
    mob:addStatusEffect(EFFECT_ICE_SPIKES, 50, 0, 0);
    mob:getStatusEffect(EFFECT_ICE_SPIKES):setFlag(32);
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMod(MOD_ICERES, 100); -- LSB ICE_MEVA → DSP ICERES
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
    dmg = addBonusesAbility(mob, ELE_ICE, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_ICE, 0);
    dmg = adjustForTarget(target, dmg, ELE_ICE);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_ICE, dmg);
    if (dmg < 0) then
        dmg = 0;
    end
    return SUBEFFECT_ICE_SPIKES, 44, dmg;
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local dmg = math.floor(damage / 2);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_ICE, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_ICE, 0);
    dmg = adjustForTarget(target, dmg, ELE_ICE);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_ICE, dmg);
    if (dmg < 0) then
        dmg = 0;
    end
    return SUBEFFECT_ICE_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    -- Double Attack rate increases as HP decreases
    local doubleAttack = math.floor((100 - mob:getHPP()) * 0.5);
    if (doubleAttack < 1) then
        doubleAttack = 1;
    elseif (doubleAttack > 100) then
        doubleAttack = 100;
    end
    if (mob:getMod(MOD_DOUBLE_ATTACK) ~= doubleAttack) then
        mob:setMod(MOD_DOUBLE_ATTACK, doubleAttack);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
