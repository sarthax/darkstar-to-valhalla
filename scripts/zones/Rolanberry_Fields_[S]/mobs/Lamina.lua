-----------------------------------
-- Area: Rolanberry Fields [S]
--   NM: Lamina
-- Ported from LSB ee1f794 scripts/zones/Rolanberry_Fields_[S]/mobs/Lamina.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: BIND, GRAVITY, LIGHT_SLEEP, DARK_SLEEP, PETRIFY
    -- No DSP IMMUNITY bit for: PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 7)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 115);
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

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
    UpdateNMSpawnPoint(mob:getID());
    mob:setRespawnTime(math.random(5400, 7200)); -- LSB 5400-7200s
end;
