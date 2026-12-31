-----------------------------------
-- Area: Rolanberry Fields [S]
--    NM: Dyinyinga
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onMobSpawn(mob)
    mob:speed(100);
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 15, EFFECT_SLOW, ELE_EARTH, SUBEFFECT_DEFENSE_DOWN, 307, 0, 45);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
