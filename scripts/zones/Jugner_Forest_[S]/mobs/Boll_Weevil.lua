-----------------------------------
--  NM: Boll_Weevil
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 25, EFFECT_BLINDNESS, ELE_DARK, SUBEFFECT_BLIND, 20, 0, 60);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(5400, 7200));
end;
