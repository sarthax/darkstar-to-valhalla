-----------------------------------
-- Area: Ordelle's Caves
--   NM: Donggu
-- Ported from LSB ee1f794
-- Skipped: xi.hunts, xi.magian
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMod(MOD_DOUBLE_ATTACK, 5);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if (math.random(1, 100) > 25) then
        return 0, 0, 0;
    end
    if (target:hasStatusEffect(EFFECT_BLINDNESS) == true) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_BLINDNESS, 20, 0, 60);
    return SUBEFFECT_BLIND, msgBasic.ADD_EFFECT_STATUS, EFFECT_BLINDNESS;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
