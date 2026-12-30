-----------------------------------
-- Area: Castle Oztroja
--   NM: Odontotyrannus
-- Ported from LSB ee1f794. Own pool 7028 (cmbDmgMult 250);
-- shared pool 2944 remains for Castle Oztroja [S].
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
    mob:setMod(MOD_STORETP, 125);
    mob:setMod(MOD_ATT, 125); -- LSB ATT 125 only (no unsourced ATT bonus)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
