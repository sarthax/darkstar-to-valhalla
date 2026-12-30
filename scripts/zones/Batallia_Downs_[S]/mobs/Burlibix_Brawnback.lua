-----------------------------------
-- Area: Batallia Downs [S]
--   NM: Burlibix Brawnback
-- Ported from LSB ee1f794
-- Skipped: xi.hunts; STUN_MEVA -> MOD_STUNRES
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:addMod(MOD_STUNRES, 50);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
