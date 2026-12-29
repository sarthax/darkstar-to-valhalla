-----------------------------------
-- Area: Temple of Uggalepih
--   NM: Death from Above
-- Ported from LSB ee1f794: poison additional effect.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
    mob:setMobMod(MOBMOD_GIL_MIN, 1200);
    mob:setMobMod(MOBMOD_GIL_MAX, 1200);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 0);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local chance = 15;
    local resist = applyResistanceAddEffect(mob, target, ELE_WATER, EFFECT_POISON);
    if (math.random(0, 99) >= chance or resist <= 0.5) then
        return 0, 0, 0;
    end
    local duration = math.random(20, 30);
    if (target:hasStatusEffect(EFFECT_POISON) == false) then
        target:addStatusEffect(EFFECT_POISON, 4, 3, duration);
    end
    return SUBEFFECT_POISON, msgBasic.ADD_EFFECT_STATUS, EFFECT_POISON;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
