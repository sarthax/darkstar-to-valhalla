-----------------------------------
-- Area: Maze of Shakhrami
--  Mob: Aroma Crawler
-- Ported from LSB ee1f794
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if (math.random(1, 100) > 20) then
        return 0, 0, 0;
    end
    if (target:hasStatusEffect(EFFECT_SLOW) == true) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_SLOW, 15, 0, 30);
    return SUBEFFECT_DEFENSE_DOWN, msgBasic.ADD_EFFECT_STATUS, EFFECT_SLOW;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
