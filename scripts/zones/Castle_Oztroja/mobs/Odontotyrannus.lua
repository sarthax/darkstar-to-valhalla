-----------------------------------
-- Area: Castle Oztroja
--   NM: Odontotyrannus
-- Ported from LSB ee1f794. Pool 2944 shared with Castle Oztroja [S] — no pool
-- UPDATE; BASE_DAMAGE_MULTIPLIER 250 via script mods only.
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
    mob:setMod(MOD_ATT, 125);
    -- LSB cmbDmgMult 250 (shared pool — script-only)
    mob:addMod(MOD_ATT, 100);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
