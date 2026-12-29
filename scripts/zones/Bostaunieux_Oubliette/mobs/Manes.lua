-----------------------------------
-- Area: Bostaunieux Oubliette
--   NM: Manes
-- Ported from LSB ee1f794: ADD_EFFECT Terror
-----------------------------------
require("scripts/globals/status");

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
    -- Biast-style Terror additional effect
    if ((math.random(1, 15) ~= 5) or (target:hasStatusEffect(EFFECT_TERROR) == true)) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_TERROR, 1, 0, 5);
    mob:resetEnmity(target);
    return SUBEFFECT_NONE, 0, EFFECT_TERROR;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
