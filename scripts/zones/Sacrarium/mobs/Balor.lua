-----------------------------------
-- Area: Sacrarium
--   NM: Balor
-- Ported from LSB ee1f794 scripts/zones/Sacrarium/mobs/Balor.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMod(MOD_DOUBLE_ATTACK, 30);
    -- LSB immunities: SILENCE, PLAGUE, TERROR, PETRIFY
    -- No DSP IMMUNITY bit for: PLAGUE, TERROR, PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 16)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- TODO(DSP): LSB *_RES_RANK mods — no MOD_*_RES_RANK in status.lua
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
