-----------------------------------
-- Area: Qu'Bia Arena
--  Mob: Son of Anansi
-- Ported from LSB ee1f794 (Come Into My Parlor)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_CHARMABLE, 1);
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if (math.random(1, 100) > 20) then
        return 0, 0, 0;
    end
    if (target:hasStatusEffect(EFFECT_POISON) == true) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_POISON, 50, 3, 40);
    return SUBEFFECT_POISON, msgBasic.ADD_EFFECT_STATUS, EFFECT_POISON;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
