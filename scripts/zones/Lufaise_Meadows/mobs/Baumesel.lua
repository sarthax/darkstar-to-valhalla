-----------------------------------
-- Area: Lufaise Meadows
--   NM: Baumesel
-- Ported from LSB ee1f794 scripts/zones/Lufaise_Meadows/mobs/Baumesel.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    -- LSB immunities: LIGHT_SLEEP, PETRIFY, PLAGUE
    -- No DSP IMMUNITY bit for: PETRIFY, PLAGUE
    -- SQL immunity fill only if pool currently 0 (desired mask 1)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
