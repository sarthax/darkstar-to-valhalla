-----------------------------------
-- Area: Lufaise Meadows
--   NM: Flockbock
-- Ported from LSB ee1f794 scripts/zones/Lufaise_Meadows/mobs/Flockbock.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default
--   and only when the pool is not shared by differently-named mobs in other zones.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose, unsupported RES_RANK
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 50);
    mob:addMod(MOD_STORETP, 25);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;

-----------------------------------
-- onMobDespawn
-----------------------------------

function onMobDespawn(mob)
    mob:setRespawnTime(math.random(3600, 7200)); -- LSB 3600-7200s
end;
