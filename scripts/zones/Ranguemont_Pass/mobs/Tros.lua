-----------------------------------
-- Area: Ranguemont Pass
--   NM: Tros
-- Ported from LSB ee1f794; Painful Memory vars retained
-- SQL: pool 4041 cmbDmgMult 150 (exclusive)
-- Skipped: addImmunity Lua, RES_RANK, SLASH/PIERCE/IMPACT/HTH_SDT
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/keyitems");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 35);
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 125);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local dmg = math.random(150, 200);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_WATER, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_WATER, 0);
    dmg = adjustForTarget(target, dmg, ELE_WATER);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_WATER, dmg);
    if (math.random(1, 100) > 20) then
        return 0, 0, 0;
    end
    return SUBEFFECT_WATER_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    if (player:hasKeyItem(MERTAIRES_BRACELET)) then
        player:setVar("TrosKilled", 1);
        player:setVar("Tros_Timer", os.time());
    end
end;
