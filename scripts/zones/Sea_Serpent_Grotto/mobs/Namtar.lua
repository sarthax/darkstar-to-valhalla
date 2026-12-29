-----------------------------------
-- Area: Sea Serpent Grotto
--   NM: Namtar
-- Ported from LSB ee1f794; GoV regime retained
-- SQL: pool 2803 cmbDmgMult 150 (exclusive)
-- Skipped: addImmunity Lua, xi.hunts, magian
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/groundsofvalor");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 1200);
    mob:setMobMod(MOBMOD_GIL_MAX, 1200);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    checkGoVregime(player, mob, 805, 2);
end;
