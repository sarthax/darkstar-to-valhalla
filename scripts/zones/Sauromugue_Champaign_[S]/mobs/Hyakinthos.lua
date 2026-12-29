-----------------------------------
-- Area: Sauromugue Champaign [S]
--   NM: Hyakinthos
-- Ported from LSB ee1f794: paralysis additional effect.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1, 100) > 50) or (target:hasStatusEffect(EFFECT_PARALYSIS) == true)) then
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
    UpdateNMSpawnPoint(mob:getID());
    mob:setRespawnTime(math.random(5400, 7200)); -- LSB 5400-7200s
end;
