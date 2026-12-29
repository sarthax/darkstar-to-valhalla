-----------------------------------
-- Area: Rolanberry Fields [S]
--   NM: Delicieuse Delphine
-- Ported from LSB ee1f794: paralysis additional effect.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 5);
    mob:setMod(MOD_TRIPLE_ATTACK, 50);
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1, 100) > 50) or (target:hasStatusEffect(EFFECT_PARALYSIS) == true)) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_PARALYSIS, 20, 0, 30);
    return SUBEFFECT_PARALYSIS, msgBasic.ADD_EFFECT_STATUS, EFFECT_PARALYSIS;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
