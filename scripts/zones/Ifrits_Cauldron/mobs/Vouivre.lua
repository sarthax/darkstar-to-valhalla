-----------------------------------
-- Area: Ifrits Cauldron
--   NM: Vouivre
-- Ported from LSB ee1f794 scripts/zones/Ifrits_Cauldron/mobs/Vouivre.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 18000);
    mob:setMobMod(MOBMOD_GIL_MAX, 18000);
    mob:setMod(MOD_DOUBLE_ATTACK, 50);
    -- LSB immunities: SILENCE, LIGHT_SLEEP, DARK_SLEEP, TERROR, PETRIFY
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 17)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_REGEN, 50);
    -- LSB BASE_DAMAGE_MULTIPLIER 150 -> cmbDmgMult SQL if default 100
    mob:setMod(MOD_TRIPLE_ATTACK, 30);

end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
