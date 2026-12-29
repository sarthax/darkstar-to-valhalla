-----------------------------------
-- Area: Rolanberry Fields [S]
--   NM: Lamina
-- Ported from LSB ee1f794: ADD_EFFECT on spawn; slow AE (SUBEFFECT_DEFENSE_DOWN).
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 115);
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    if ((math.random(1, 100) > 5) or (target:hasStatusEffect(EFFECT_SLOW) == true)) then
        return 0, 0, 0;
    end
    target:addStatusEffect(EFFECT_SLOW, 10, 0, 30);
    -- LSB ae.SLOW uses subEffect DEFENSE_DOWN; DSP has no SUBEFFECT_SLOW
    return SUBEFFECT_DEFENSE_DOWN, msgBasic.ADD_EFFECT_STATUS, EFFECT_SLOW;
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
