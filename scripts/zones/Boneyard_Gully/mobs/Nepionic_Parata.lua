-----------------------------------
-- Area: Boneyard Gully
--  Mob: Nepionic Parata
-- ENM: Shell We Dance?
-- Ported from LSB ee1f794
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_REGAIN, 200);
    mob:setMod(MOD_DOUBLE_ATTACK, 0);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
