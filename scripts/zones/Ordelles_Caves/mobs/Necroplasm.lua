-----------------------------------
-- Area: Ordelles Caves
--   NM: Necroplasm
-- Ported from LSB ee1f794: EXP_BONUS -100, ADD_EFFECT Paralyze
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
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
