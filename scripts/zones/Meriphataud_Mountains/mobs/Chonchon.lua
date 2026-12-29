-----------------------------------
-- Area: Meriphataud Mountains
--   NM: Chonchon
-- Ported from LSB ee1f794: ADD_EFFECT Earth, DOUBLE_ATTACK 20
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMod(MOD_DOUBLE_ATTACK, 20);
end;

function onAdditionalEffect(mob, target, damage)
    local dmg = math.floor(damage / 2);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_EARTH, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_EARTH, 0);
    dmg = adjustForTarget(target, dmg, ELE_EARTH);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_EARTH, dmg);
    return SUBEFFECT_EARTH_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(3600, 5400));
end;
