-----------------------------------
-- Area: Xarcabard [S]
--   NM: Graoully
-- Ported from LSB ee1f794 (ADD_EFFECT Plague — water resist, power 1, 60s)
-- Stacked with upstream #257 red_dragon family mixin
-- Immunities: sql/mob_pools.sql pool 1790
-- LSB also sets sleep/silence immunities via addImmunity; Valhalla has no Lua addImmunity
-- binding (SQL pool immunities only). Silence-regain from red_dragon will not fire if the
-- pool is silence-immune — verify pool flags locally.
-----------------------------------
mixins = { require("scripts/mixins/families/red_dragon") }

require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/utils");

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
    -- LSB ee1f794 xi.mob.ae.PLAGUE: 25%, water, power 1, duration 60 * resist
    local chance = 25;
    local resist = applyResistanceAddEffect(mob, target, ELE_WATER, EFFECT_PLAGUE);
    if (math.random(0, 99) >= chance or resist <= 0.5 or target:hasStatusEffect(EFFECT_PLAGUE)) then
        return 0, 0, 0;
    end
    local duration = utils.clamp(60 * resist, 1, 60);
    target:addStatusEffect(EFFECT_PLAGUE, 1, 3, duration);
    return SUBEFFECT_PLAGUE, msgBasic.ADD_EFFECT_STATUS, EFFECT_PLAGUE;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
