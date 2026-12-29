-----------------------------------
-- Area: Castle Zvahl Baileys
--   NM: Likho
-- Ported from LSB ee1f794 scripts/zones/Castle_Zvahl_Baileys/mobs/Likho.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP, TERROR, GRAVITY, BIND, SILENCE
    -- No DSP IMMUNITY bit for: TERROR
    -- SQL immunity fill only if pool currently 0 (desired mask 23)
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
    mob:setRespawnTime(math.random(3600, 4200)); -- LSB 3600-4200s
end;
