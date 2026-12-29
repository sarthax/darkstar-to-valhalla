-----------------------------------
-- Area: North Gustaberg [S]
--   NM: Gloomanita
-- Ported from LSB ee1f794: ADD_EFFECT Poison power 5
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    local chance = 25;
    local resist = applyResistanceAddEffect(mob, target, ELE_WATER, EFFECT_POISON);
    if (math.random(0, 99) >= chance or resist <= 0.5 or target:hasStatusEffect(EFFECT_POISON)) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_POISON, 5, 3, 30);
    return SUBEFFECT_POISON, msgBasic.ADD_EFFECT_STATUS, EFFECT_POISON;
end;

function onMobDeath(mob, player, isKiller)
end;
