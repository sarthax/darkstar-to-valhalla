-----------------------------------
-- Area: North Gustaberg [S]
--    NM: Gloomanita
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 25, EFFECT_POISON, ELE_WATER, SUBEFFECT_POISON, 5, 3, 30);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
