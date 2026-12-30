-----------------------------------
-- Area: Arrapago Reef
--   NM: Euryale
-- Ported from LSB ee1f794
-- Skipped: xi.hunts
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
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
    local chance = 100;
    local resist = applyResistanceAddEffect(mob, target, ELE_EARTH, EFFECT_PETRIFICATION);
    if (math.random(0, 99) >= chance or resist <= 0.5) then
        return 0, 0, 0;
    end
    if (target:hasStatusEffect(EFFECT_PETRIFICATION) == true) then
        return 0, 0, 0;
    end
    local duration = math.floor(30 * resist);
    target:addStatusEffect(EFFECT_PETRIFICATION, 1, 0, duration);
    return SUBEFFECT_PETRIFY, msgBasic.ADD_EFFECT_STATUS, EFFECT_PETRIFICATION;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
