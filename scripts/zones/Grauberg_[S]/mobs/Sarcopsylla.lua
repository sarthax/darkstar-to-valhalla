-----------------------------------
-- Area: Grauberg [S]
--   NM: Sarcopsylla
-- Ported from LSB ee1f794: fire additional effect (damage/2).
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
mixins = { require("scripts/mixins/families/chigoe") }

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_TRIPLE_ATTACK, 100);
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
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
