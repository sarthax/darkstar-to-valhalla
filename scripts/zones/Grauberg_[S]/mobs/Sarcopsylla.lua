-----------------------------------
-- Area: 
--  MOB: Chigoe
-----------------------------------

--
require("scripts/globals/status");
require("scripts/globals/wotg_nm");

mixins = { require("scripts/mixins/families/chigoe") }

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
end;

function onMobSpawn(mob)
    mob:setMod(MOD_TRIPLE_ATTACK, 100);
end;

function onMonsterMagicPrepare(mob, target)
    -- Fire III, Firaga III, Flare, Burn
    local spells = { 146, 176, 204, 235 };
    return spells[math.random(1, #spells)];
end;

function onAdditionalEffect(mob, target, damage)
    return wotgAddDamage(mob, target, damage / 2, ELE_FIRE, SUBEFFECT_FIRE_DAMAGE);
end;

function onMobDeath(mob, player, isKiller)
end;
