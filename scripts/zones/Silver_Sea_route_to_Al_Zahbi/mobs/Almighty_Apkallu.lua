-----------------------------------
-- Area: Silver Sea route to Al Zahbi
--   NM: Almighty Apkallu
-- Ported from LSB ee1f794 scripts/zones/Silver_Sea_route_to_Al_Zahbi/mobs/Almighty_Apkallu.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: LIGHT_SLEEP, DARK_SLEEP, TERROR, PETRIFY, GRAVITY, PLAGUE, PARALYZE
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY, PLAGUE
    -- SQL immunity fill only if pool currently 0 (desired mask 35)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_REGAIN, 300);
    mob:setMod(MOD_DMGMAGIC, -2500);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
