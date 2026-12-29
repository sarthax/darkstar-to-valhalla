-----------------------------------
-- Area: Ordelles Caves
--   NM: Agar Agar
-- Ported from LSB ee1f794: ADD_EFFECT Paralyze
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1,100) > 25) or target:hasStatusEffect(EFFECT_PARALYSIS)) then
        return 0,0,0;
    end
    target:addStatusEffect(EFFECT_PARALYSIS, 20, 0, 30);
    return SUBEFFECT_PARALYSIS, msgBasic.ADD_EFFECT_STATUS, EFFECT_PARALYSIS;
end;

function onMobDeath(mob, player, isKiller)
end;
