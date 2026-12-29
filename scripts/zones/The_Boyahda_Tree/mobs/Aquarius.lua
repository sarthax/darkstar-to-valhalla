-----------------------------------
-- Area: The Boyahda Tree
--   NM: Aquarius
-- Ported from LSB ee1f794: water additional effect (damage/2).
-- Pool 206 shared with Nyzul Isle — no pool UPDATE.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
    mob:setMobMod(MOBMOD_GIL_MIN, 18000);
    mob:setMobMod(MOBMOD_GIL_MAX, 18000);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_DEF, 1100);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local chance = 25;
    if (math.random(0, 99) >= chance) then
        return 0, 0, 0;
    end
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
