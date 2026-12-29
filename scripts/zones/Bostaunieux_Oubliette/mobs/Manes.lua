-----------------------------------
-- Area: Bostaunieux Oubliette
--   NM: Manes
-- Ported from LSB ee1f794: ADD_EFFECT Terror (20%, SUBEFFECT_PARALYSIS)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    -- LSB ee1f794 xi.mob.ae.TERROR: 20% chance, SUBEFFECT_PARALYSIS, duration 5
    if ((math.random(0, 99) >= 20) or (target:hasStatusEffect(EFFECT_TERROR) == true)) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_TERROR, 1, 0, 5);
    mob:resetEnmity(target);
    return SUBEFFECT_PARALYSIS, msgBasic.ADD_EFFECT_STATUS, EFFECT_TERROR;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
