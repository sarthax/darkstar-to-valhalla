-----------------------------------
-- Area: Meriphataud Mountains [S]
--   NM: Bloodlapper
-- Ported from LSB ee1f794 scripts/zones/Meriphataud_Mountains_[S]/mobs/Bloodlapper.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose tables, unsupported RES_RANK mods
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 1800);
    -- LSB immunities: SILENCE
    -- SQL immunity fill only if pool currently 0 (desired mask 16)
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
