-----------------------------------
-- Area: Gusgen Mines
--   NM: Juggler Hecatomb
-- Ported from LSB ee1f794: ADD_EFFECT Water, DOUBLE_ATTACK 15
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMod(MOD_DOUBLE_ATTACK, 15);
end;

function onAdditionalEffect(mob, target, damage)
    local dmg = math.floor(damage / 2);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_WATER, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_WATER, 0);
    dmg = adjustForTarget(target, dmg, ELE_WATER);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_WATER, dmg);
    return SUBEFFECT_WATER_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(3600, 7200));
end;
