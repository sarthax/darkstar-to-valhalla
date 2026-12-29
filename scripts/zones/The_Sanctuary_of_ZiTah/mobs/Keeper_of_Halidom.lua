-----------------------------------
-- Area: The Sanctuary of ZiTah
--   NM: Keeper of Halidom
-- Ported from LSB ee1f794. Pool 2203 shared with Nyzul — no pool UPDATE;
-- BASE_DAMAGE_MULTIPLIER 150 approximated via script ATT.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:addMod(MOD_ATT, 50);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
