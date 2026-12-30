-----------------------------------
-- Area: Ranguemont Pass
--   NM: Hyakume
-- Ported from LSB ee1f794
-- Skipped: addImmunity Lua, onMobMobskillChoose, xi.hunts/magian
-- Shared pool Aipaloovik — no cmbDmgMult edit
-----------------------------------
require("scripts/globals/status");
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
    mob:setMod(MOD_STORETP, 85);
    mob:setMod(MOD_DOUBLE_ATTACK, 10);
    mob:SetMagicCastingEnabled(false);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    -- LSB capture ~5% Curse
    if (math.random(1, 100) > 5) then
        return 0, 0, 0;
    end
    if (target:hasStatusEffect(EFFECT_CURSE_I) == true) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_CURSE_I, 13, 0, 64);
    return SUBEFFECT_CURSE, msgBasic.ADD_EFFECT_STATUS, EFFECT_CURSE_I;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
