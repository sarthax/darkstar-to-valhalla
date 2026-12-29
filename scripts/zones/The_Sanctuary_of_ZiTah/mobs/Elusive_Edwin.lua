-----------------------------------
-- Area: The Sanctuary of ZiTah
--   NM: Elusive Edwin
-- Ported from LSB ee1f794: silence additional effect.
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
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 80);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1, 100) > 25) or (target:hasStatusEffect(EFFECT_SILENCE) == true)) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_SILENCE, 1, 0, 30);
    return SUBEFFECT_SILENCE, msgBasic.ADD_EFFECT_STATUS, EFFECT_SILENCE;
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
    mob:setRespawnTime(7200 + math.random(0, 600)); -- 2 hours + 10 min window
end;
