-----------------------------------
-- Area: Vunkerl Inlet [S]
--   Mob: Pallas's Tiger (pet of Pallas)
-- Paralysis on hit, as in LandSandBoat
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddStatus(mob, target, 25, EFFECT_PARALYSIS, ELE_ICE, SUBEFFECT_PARALYSIS, 20, 0, 30);
end;

function onMobDeath(mob, player, isKiller)
end;
