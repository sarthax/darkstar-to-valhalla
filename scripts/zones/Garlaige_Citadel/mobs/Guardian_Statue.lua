-----------------------------------
-- Area: Garlaige Citadel
--  Mob: Guardian Statue
-- Ported from LSB ee1f794
-- Skipped: addImmunity; BASE_DAMAGE_MULTIPLIER
-- LSB UDMGMAGIC -7500 -> DSP -75; SDT -5000 -> *RES 500 (50% taken)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_UDMGMAGIC, -75);
    mob:setMod(MOD_SLASHRES, 500);
    mob:setMod(MOD_PIERCERES, 500);
    mob:setMod(MOD_IMPACTRES, 500);
    mob:setMod(MOD_HTHRES, 500);
    mob:setMod(MOD_STORETP, 250); -- 4 hits to 1k TP (LSB)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
