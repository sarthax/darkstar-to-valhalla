-----------------------------------
-- Area: Fort Karugo-Narugo [S]
--    NM: Demoiselle_Desolee
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 25, EFFECT_PARALYSIS, ELE_ICE, SUBEFFECT_PARALYSIS, 20, 0, 60);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
