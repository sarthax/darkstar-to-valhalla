-----------------------------------
-- Area: Valkurm Dunes
--   NM: Doman
-- Ported from LSB ee1f794; Yomi Okuri kill counter retained
-- SQL: pool 1077 cmbDmgMult 200 (exclusive)
-- Skipped: addImmunity Lua, RES_RANK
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
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMobMod(MOBMOD_NO_STANDBACK, 1);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    -- LSB: HP_DRAIN 100% chance, power 47
    local power = 47;
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    power = addBonusesAbility(mob, ELE_DARK, target, power, params);
    power = power * applyResistanceAddEffect(mob, target, ELE_DARK, 0);
    power = adjustForTarget(target, power, ELE_DARK);
    power = finalMagicNonSpellAdjustments(mob, target, ELE_DARK, power);
    if (power < 0) then
        power = 0;
    end
    return SUBEFFECT_HP_DRAIN, msgBasic.ADD_EFFECT_HP_DRAIN, mob:addHP(power);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    if (player:hasKeyItem(YOMOTSU_HIRASAKA)) then
        player:setVar("OkuriNMKilled", player:getVar("OkuriNMKilled") + 1);
    end
end;
