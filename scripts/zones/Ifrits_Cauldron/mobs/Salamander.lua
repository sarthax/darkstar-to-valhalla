-----------------------------------
-- Area: Ifrits Cauldron
--   NM: Salamander
-- Bastok Mission 6-2 (Pirate's Cove) + LSB NM behavior
-- Ported from LSB ee1f794 / stacked with upstream #139
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB Salamander: idle despawn after 180s if unclaimed (#139 + #112)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    -- LSB immunities: SILENCE, PETRIFY, TERROR, LIGHT_SLEEP, DARK_SLEEP
    -- No DSP IMMUNITY bit for: PETRIFY, TERROR
    -- SQL immunity fill only if pool currently 0 (desired mask 17)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_STORETP, 150);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
