-----------------------------------
-- Area: Xarcabard
--   NM: Ereshkigal
-- Ported from LSB ee1f794: dark additional effect (damage/2).
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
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
    dmg = addBonusesAbility(mob, ELE_DARK, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_DARK, 0);
    dmg = adjustForTarget(target, dmg, ELE_DARK);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_DARK, dmg);
    if (dmg < 0) then
        dmg = 0;
    end
    return SUBEFFECT_DARKNESS_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
