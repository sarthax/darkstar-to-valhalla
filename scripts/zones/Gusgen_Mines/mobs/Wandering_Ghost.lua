-----------------------------------
-- Area: Gusgen Mines
--   NM: Wandering Ghost
-- Ported from LSB ee1f794: DARK_RES_RANK 10, ICE_RES_RANK 10 on spawn.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_DARK_RES_RANK, 10);
    mob:setMod(MOD_ICE_RES_RANK, 10);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
