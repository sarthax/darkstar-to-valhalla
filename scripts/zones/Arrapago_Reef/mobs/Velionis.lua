-----------------------------------
-- Area: Arrapago Reef
--  ZNM: Velionis
-- Ported from LSB ee1f794
-- Skipped: rage mixin (not ported); modern spike damage table API
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_AUTO_SPIKES, mob:getShortID());
    mob:addStatusEffect(EFFECT_BLAZE_SPIKES, 250, 0, 0);
    mob:getStatusEffect(EFFECT_BLAZE_SPIKES):setFlag(32);
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:SetAutoAttackEnabled(false);
    mob:setMod(MOD_FASTCAST, 15);
    mob:setLocalVar("HPP", 90);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 10);
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    local fastCast = mob:getLocalVar("HPP");
    if (mob:getHPP() <= fastCast) then
        if (mob:getHPP() > 10) then
            mob:addMod(MOD_FASTCAST, 15);
            mob:setLocalVar("HPP", mob:getHPP() - 10);
        end
    end
end;

-----------------------------------
-- onSpikesDamage
-----------------------------------

function onSpikesDamage(mob, target, damage)
    -- LSB: no spike damage while casting
    if (mob:hasStatusEffect(EFFECT_BLAZE_SPIKES) == false) then
        return 0, 0, 0;
    end
    local INT_diff = mob:getStat(MOD_INT) - target:getStat(MOD_INT);
    if (INT_diff > 20) then
        INT_diff = 20 + ((INT_diff - 20) * 0.5);
    end
    local dmg = ((damage + INT_diff) * 0.5);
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
    return SUBEFFECT_BLAZE_SPIKES, 44, dmg;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
