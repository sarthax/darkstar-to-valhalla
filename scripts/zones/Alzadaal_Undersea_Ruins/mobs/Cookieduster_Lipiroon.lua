-----------------------------------
-- Area: Alzadaal Undersea Ruins
--   NM: Cookieduster Lipiroon
-- Ported from LSB ee1f794 (ADD_EFFECT Poison power 70)
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/utils");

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
    local chance = 25;
    local resist = applyResistanceAddEffect(mob, target, ELE_WATER, EFFECT_POISON);
    if (math.random(0, 99) >= chance or resist <= 0.5) then
        return 0, 0, 0;
    end
    local duration = utils.clamp(30 * resist, 1, 30);
    if (target:hasStatusEffect(EFFECT_POISON) == false) then
        target:addStatusEffect(EFFECT_POISON, 70, 3, duration);
    end
    return SUBEFFECT_POISON, msgBasic.ADD_EFFECT_STATUS, EFFECT_POISON;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
