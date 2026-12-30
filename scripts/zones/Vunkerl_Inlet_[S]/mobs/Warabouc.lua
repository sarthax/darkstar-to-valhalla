-----------------------------------
-- Area: Vunkerl Inlet [S]
--   NM: Warabouc
-- Ported from LSB ee1f794: despawn respawn 7200 + random(0,600)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setRespawnTime(7200 + math.random(0, 600)); -- LSB 2h + 10m window
end;
