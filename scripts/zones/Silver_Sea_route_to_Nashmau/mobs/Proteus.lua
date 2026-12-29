-----------------------------------
-- Area: Silver Sea route to Nashmau
--   NM: Proteus
-- Ported from LSB ee1f794 scripts/zones/Silver_Sea_route_to_Nashmau/mobs/Proteus.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: LIGHT_SLEEP, DARK_SLEEP, TERROR, PETRIFY, SILENCE
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 17)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_TRIPLE_ATTACK, 100);
    mob:setMod(MOD_ACC, 250);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
