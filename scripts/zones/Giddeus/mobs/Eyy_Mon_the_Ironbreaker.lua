-----------------------------------
-- Area: Giddeus
--   NM: Eyy Mon the Ironbreaker
-- Ported from LSB ee1f794 scripts/zones/Giddeus/mobs/Eyy_Mon_the_Ironbreaker.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 20);
    mob:setMobMod(MOBMOD_GIL_MAX, 40);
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
    mob:setRespawnTime(math.random(240, 360)); -- LSB 240-360s
end;
