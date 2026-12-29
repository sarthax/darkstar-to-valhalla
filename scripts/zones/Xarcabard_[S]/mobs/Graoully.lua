-----------------------------------
-- Area: Xarcabard [S]
--   NM: Graoully
-- Ported from LSB ee1f794 (ADD_EFFECT Plague)
-- Immunities: sql/mob_pools.sql pool 1790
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
    local resist = applyResistanceAddEffect(mob, target, ELE_DARK, EFFECT_PLAGUE);
    if (math.random(0, 99) >= chance or resist <= 0.5 or target:hasStatusEffect(EFFECT_PLAGUE)) then
        return 0, 0, 0;
    end
    local duration = utils.clamp(30 * resist, 1, 60);
    target:addStatusEffect(EFFECT_PLAGUE, 5, 3, duration);
    return SUBEFFECT_PLAGUE, msgBasic.ADD_EFFECT_STATUS, EFFECT_PLAGUE;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
