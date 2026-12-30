-----------------------------------
-- Area: Yuhtunga Jungle
--  Mob: Nasus
-- Ported from LSB ee1f794
-- Skipped: addImmunity; Tuning Out QM kill counter (needs MobIDs)
-- Poison AE power 15 (LSB)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if (target:hasStatusEffect(EFFECT_POISON) == true) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_POISON, 15, 3, 30);
    return SUBEFFECT_POISON, msgBasic.ADD_EFFECT_STATUS, EFFECT_POISON;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
