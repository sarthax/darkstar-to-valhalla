-----------------------------------
-- Area: Ifrits Cauldron
--   NM: Tyrannic Tunnok
-- Ported from LSB ee1f794 scripts/zones/Ifrits_Cauldron/mobs/Tyrannic_Tunnok.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_GIL_MIN, 6000);
    mob:setMobMod(MOBMOD_GIL_MAX, 6000);
    -- LSB immunities: LIGHT_SLEEP, DARK_SLEEP, POISON
    -- SQL immunity fill only if pool currently 0 (desired mask 257)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    -- LSB BASE_DAMAGE_MULTIPLIER 150 -> cmbDmgMult SQL if default 100
    mob:setMod(MOD_STORETP, 90);

end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported (no DSP equivalents).

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
