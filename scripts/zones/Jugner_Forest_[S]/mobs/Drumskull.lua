-----------------------------------
-- Area: Jugner Forest [S]
--    NM: Drumskull
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");
require("scripts/globals/wotg_lottery");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onMobSpawn(mob)
    mob:SetMagicCastingEnabled(false);
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 20, EFFECT_PETRIFICATION, ELE_EARTH, SUBEFFECT_PETRIFY, 1, 0, 30);
end;

function onMobDeath(mob, player, isKiller)
end;

function onMobDespawn(mob)
    wotgLotteryNmDespawn(mob);
end;
