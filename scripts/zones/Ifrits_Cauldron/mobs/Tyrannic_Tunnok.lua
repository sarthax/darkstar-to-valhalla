-----------------------------------
-- Area: Ifrits Cauldron
--   NM: Tyrannic Tunnok
-- Ported from LSB ee1f794: poison additional effect.
-- Pool 4066 shared with Nyzul Isle — no pool UPDATE.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
    mob:setMobMod(MOBMOD_GIL_MIN, 6000);
    mob:setMobMod(MOBMOD_GIL_MAX, 6000);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 90);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    -- LSB ee1f794 xi.mob.ae.POISON defaults: 25% chance, water resist, 30s * resist, power 50
    local chance = 25;
    local resist = applyResistanceAddEffect(mob, target, ELE_WATER, EFFECT_POISON);
    if (math.random(0, 99) >= chance or resist <= 0.5) then
        return 0, 0, 0;
    end
    local duration = 30 * resist;
    if (target:hasStatusEffect(EFFECT_POISON) == false) then
        target:addStatusEffect(EFFECT_POISON, 50, 3, duration);
    end
    return SUBEFFECT_POISON, msgBasic.ADD_EFFECT_STATUS, EFFECT_POISON;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
