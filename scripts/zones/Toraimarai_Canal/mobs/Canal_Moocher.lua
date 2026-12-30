-----------------------------------
-- Area: Toraimarai Canal
--   NM: Canal Moocher
-- Ported from LSB ee1f794
-- Skipped: xi.hunts; shared Chigoe/Makara pool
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
    if (target:hasStatusEffect(EFFECT_PLAGUE) == true) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_PLAGUE, 5, 3, 60);
    return SUBEFFECT_PLAGUE, msgBasic.ADD_EFFECT_STATUS, EFFECT_PLAGUE;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
