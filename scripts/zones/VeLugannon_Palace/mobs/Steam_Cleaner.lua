-----------------------------------
-- Area: VeLugannon Palace
--   NM: Steam Cleaner
-- Ported from LSB ee1f794 (ADD_EFFECT TP drain 500-1000)
-- Immunities/cmbDmgMult: sql/mob_pools.sql pool 3763
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local chance = 25;
    if (math.random(0, 99) >= chance) then
        return 0, 0, 0;
    end
    local drain = math.random(500, 1000);
    target:delTP(drain);
    return SUBEFFECT_TP_DRAIN, msgBasic.ADD_EFFECT_TP_DRAIN, drain;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
