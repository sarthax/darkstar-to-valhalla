-----------------------------------
-- Area: Grauberg [S]
--   NM: Kotan-kor Kamuy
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
    if (target:hasStatusEffect(EFFECT_STUN) == true) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_STUN, 1, 0, 5);
    return SUBEFFECT_STUN, msgBasic.ADD_EFFECT_STATUS, EFFECT_STUN;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
