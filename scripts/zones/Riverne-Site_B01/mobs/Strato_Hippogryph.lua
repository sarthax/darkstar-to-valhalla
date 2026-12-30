-----------------------------------
-- Area: Riverne - Site_B01
--  Mob: Strato Hippogryph
-- Ported from LSB ee1f794
-- Skipped: ae.WEIGHT exact subeffect (DSP has no SUBEFFECT_WEIGHT; use WEIGHT status)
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
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if (math.random(1, 100) > 25) then
        return 0, 0, 0;
    end
    if (target:hasStatusEffect(EFFECT_WEIGHT) == true) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_WEIGHT, 50, 0, 30);
    return SUBEFFECT_DEFENSE_DOWN, msgBasic.ADD_EFFECT_STATUS, EFFECT_WEIGHT;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
