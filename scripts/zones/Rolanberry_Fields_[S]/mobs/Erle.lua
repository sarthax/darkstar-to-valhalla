-----------------------------------
-- Area: Rolanberry Fields [S]
--    NM: Erle
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onMobSpawn(mob)
    mob:setMod(MOD_TRIPLE_ATTACK, 35);
    mob:setMod(MOD_MDEF, 100);
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddDamage(mob, target, damage / 2, ELE_WIND, SUBEFFECT_WIND_DAMAGE);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
