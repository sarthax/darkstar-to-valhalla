-----------------------------------
-- Area: Grauberg [S]
--   NM: Scitalis
-- Ported from LSB ee1f794: wind additional effect (damage/2).
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 50);
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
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
