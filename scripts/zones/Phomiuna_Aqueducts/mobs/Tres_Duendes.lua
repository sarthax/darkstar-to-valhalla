-----------------------------------
-- Area: Phomiuna Aqueducts
--   NM: Tres Duendes
-- Ported from LSB ee1f794 scripts/zones/Phomiuna_Aqueducts/mobs/Tres_Duendes.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMod(MOD_TRIPLE_ATTACK, 0);
    -- LSB immunities: PETRIFY
    -- No DSP IMMUNITY bit for: PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 0)
    -- TODO(DSP): LSB xi.pet.setMobPet / callPets — no setMobPet binding here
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
    mob:setRespawnTime(math.random(75600, 86400)); -- LSB 75600-86400s
end;
