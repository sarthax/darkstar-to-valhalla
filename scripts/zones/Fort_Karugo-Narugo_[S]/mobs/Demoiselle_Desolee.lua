-----------------------------------
-- Area: Fort Karugo-Narugo [S]
--   NM: Demoiselle Desolee
-- Ported from LSB ee1f794
-- Skipped: xi.hunts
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
    if (target:hasStatusEffect(EFFECT_PARALYSIS) == true) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_PARALYSIS, 20, 0, 60);
    return SUBEFFECT_PARALYSIS, msgBasic.ADD_EFFECT_STATUS, EFFECT_PARALYSIS;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
