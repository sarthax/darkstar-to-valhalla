-----------------------------------
-- Area: Sea Serpent Grotto
--   NM: Masan
-- Ported from LSB ee1f794: TP drain additional effect.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
    mob:setMobMod(MOBMOD_GIL_MIN, 1200);
    mob:setMobMod(MOBMOD_GIL_MAX, 1200);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local chance = 25;
    if (math.random(0, 99) >= chance) then
        return 0, 0, 0;
    end
    local drain = math.random(250, 500);
    if (target:getTP() < drain) then
        drain = target:getTP();
    end
    if (drain == 0) then
        return 0, 0, 0;
    end
    target:delTP(drain);
    mob:addTP(drain);
    return SUBEFFECT_TP_DRAIN, msgBasic.ADD_EFFECT_TP_DRAIN, drain;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
