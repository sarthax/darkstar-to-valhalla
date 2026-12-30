-----------------------------------
-- Area: Western Altepa Desert
--   NM: Picolaton
-- Ported from LSB ee1f794
-- Skipped: addImmunity Lua, xi.hunts; shared pool Phorusrhacos
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 80);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local dmg = math.floor(damage / 2);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_WIND, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_WIND, 0);
    dmg = adjustForTarget(target, dmg, ELE_WIND);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_WIND, dmg);
    if (dmg < 0) then
        dmg = 0;
    end
    return SUBEFFECT_WIND_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
