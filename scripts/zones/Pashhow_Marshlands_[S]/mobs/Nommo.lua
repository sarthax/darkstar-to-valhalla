-----------------------------------
-- Area: Pashhow Marshlands [S]
--   NM: Nommo
-- Ported from LSB ee1f794: ADD_EFFECT Amnesia 10% / 30s
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1,100) > 10) or target:hasStatusEffect(EFFECT_AMNESIA)) then
        return 0,0,0;
    end
    target:addStatusEffect(EFFECT_AMNESIA, 1, 0, 30);
    return SUBEFFECT_AMNESIA, msgBasic.ADD_EFFECT_STATUS, EFFECT_AMNESIA;
end;

function onMobDeath(mob, player, isKiller)
end;
