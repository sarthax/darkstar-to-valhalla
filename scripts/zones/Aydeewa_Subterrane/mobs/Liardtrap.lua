-----------------------------------
-- Area: Aydeewa Subterrane
--   NM: Lizardtrap (spawn name Liardtrap)
-- Ported from LSB ee1f794 scripts/zones/Aydeewa_Subterrane/mobs/Lizardtrap.lua
-- ADD_EFFECT Paralysis 25% chance, power 20, 30s
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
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
    if ((math.random(1, 100) > 25) or (target:hasStatusEffect(EFFECT_PARALYSIS) == true)) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_PARALYSIS, 20, 0, 30);
    return SUBEFFECT_PARALYSIS, msgBasic.ADD_EFFECT_STATUS, EFFECT_PARALYSIS;
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(7200, 7800)); -- LSB 7200-7800s
end;
