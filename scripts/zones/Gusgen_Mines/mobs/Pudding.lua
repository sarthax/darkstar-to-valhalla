-----------------------------------
-- Area: Gusgen Mines
--   NM: Pudding (Eco Warrior)
-- Ported from LSB ee1f794: EXP_BONUS -100, ADD_EFFECT Slow, cmbDmgMult via sql
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
end;

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1, 100) >= 25) or target:hasStatusEffect(EFFECT_SLOW)) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_SLOW, 15, 0, math.random(15, 25));
    return SUBEFFECT_SLOW, msgBasic.ADD_EFFECT_STATUS, EFFECT_SLOW;
end;

function onMobDeath(mob, player, isKiller)
end;
