-----------------------------------
-- Area: FeiYin
--   NM: Sluagh
-- Ported from LSB ee1f794 scripts/zones/FeiYin/mobs/Sluagh.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: GRAVITY, BIND, PETRIFY, DARK_SLEEP, LIGHT_SLEEP, TERROR, SILENCE, PARALYZE, PLAGUE
    -- No DSP IMMUNITY bit for: PETRIFY, TERROR, PLAGUE
    -- SQL immunity fill only if pool currently 0 (desired mask 55)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- LSB BASE_DAMAGE_MULTIPLIER 200 -> cmbDmgMult SQL if default 100
    mob:setMod(MOD_STORETP, 125);

end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
