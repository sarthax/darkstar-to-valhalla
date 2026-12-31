-----------------------------------
-- Area: Pashhow Marshlands [S]
--    NM: Sugaar
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 15, EFFECT_SILENCE, ELE_WIND, SUBEFFECT_SILENCE, 1, 0, 30);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
