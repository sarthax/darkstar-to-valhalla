-----------------------------------
-- Area: Fort Karugo-Narugo [S]
--   NM: Emela-ntouka
-- Ported from LSB ee1f794: REGAIN 200, TRIPLE_ATTACK 25.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_REGAIN, 200);
    mob:setMod(MOD_TRIPLE_ATTACK, 25);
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
    mob:setRespawnTime(math.random(10800, 14400)); -- LSB 10800-14400s
end;
