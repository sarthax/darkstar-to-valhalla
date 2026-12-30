-----------------------------------
-- Area: The Shrine of Ru'Avitau
--  Mob: Genbu (Pet version)
-- Ported from LSB ee1f794
-- Skipped: hunts (n/a)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/mixins/job_special");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    JobSpecialMix.onSpawn(mob);
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMod(MOD_DOUBLE_ATTACK, 10);
    mob:setMod(MOD_COUNTER, 20);
    mob:setLocalVar("defaultATT", mob:getMod(MOD_ATT));
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    JobSpecialMix.onEngage(mob);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    JobSpecialMix.onFight(mob, target);
    -- Gains +5 attack per 1% HP lost; REGAIN below 50%
    local hp = mob:getHPP();
    local power = (100 - hp) * 5;
    mob:setMod(MOD_ATT, mob:getLocalVar("defaultATT") + power);
    if (hp < 50) then
        mob:setMod(MOD_REGAIN, 80);
    else
        mob:setMod(MOD_REGAIN, 0);
    end
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local dmg = math.floor(damage / 2);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_WATER, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_WATER, 0);
    dmg = adjustForTarget(target, dmg, ELE_WATER);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_WATER, dmg);
    if (dmg < 0) then
        dmg = 0;
    end
    return SUBEFFECT_WATER_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
