-----------------------------------
--  NM: Hyakinthos
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 50, EFFECT_PARALYSIS, ELE_ICE, SUBEFFECT_PARALYSIS, 20, 0, 30);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(5400, 7200));
end;
