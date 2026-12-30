-----------------------------------
-- Area: The Shrine of Ru'Avitau
--  Mob: Byakko (Pet version)
-- Ported from LSB ee1f794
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
    mob:setMod(MOD_DOUBLE_ATTACK, 5);
    mob:setMod(MOD_TRIPLE_ATTACK, 45);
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
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local dmg = math.floor(damage / 2);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_LIGHT, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_LIGHT, 0);
    dmg = adjustForTarget(target, dmg, ELE_LIGHT);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_LIGHT, dmg);
    if (dmg < 0) then
        dmg = 0;
    end
    return SUBEFFECT_LIGHT_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
