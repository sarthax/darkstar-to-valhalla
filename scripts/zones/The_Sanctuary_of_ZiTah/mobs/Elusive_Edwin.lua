-----------------------------------
-- Area: The Sanctuary of ZiTah
--   NM: Elusive Edwin
-- Ported from LSB ee1f794 scripts/zones/The_Sanctuary_of_ZiTah/mobs/Elusive_Edwin.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: BIND, DARK_SLEEP, GRAVITY, LIGHT_SLEEP
    -- SQL immunity fill only if pool currently 0 (desired mask 7)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 80);
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
