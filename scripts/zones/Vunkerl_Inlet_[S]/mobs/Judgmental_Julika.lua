-----------------------------------
--  NM: Judgmental_Julika
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    return wotgHpDrain(mob, target, damage);
end;

function onMobDeath(mob, player, isKiller)
end;
