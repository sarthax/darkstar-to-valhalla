-----------------------------------
--  NM: Lamina
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 115);
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 5, EFFECT_SLOW, ELE_EARTH, SUBEFFECT_DEFENSE_DOWN, 102, 0, 30);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(5400, 7200));
end;
