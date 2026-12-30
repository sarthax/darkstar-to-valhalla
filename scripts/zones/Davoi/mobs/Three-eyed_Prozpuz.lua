-----------------------------------
-- Area: Davoi
--  Mob: Three-eyed Prozpuz
-- Ported from LSB ee1f794
-- Skipped: RES_RANK, BASE_DAMAGE_MULTIPLIER
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMobMod(MOBMOD_NO_STANDBACK, 1);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 60); -- 8 hits to 1000 TP (LSB)
    mob:setMod(MOD_ATT, 240);
    mob:setMod(MOD_RATT, 170);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
