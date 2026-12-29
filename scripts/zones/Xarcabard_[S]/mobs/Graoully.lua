-----------------------------------
-- Area: Xarcabard [S]
--   NM: Graoully
-- Ported from LSB ee1f794 scripts/zones/Xarcabard_[S]/mobs/Graoully.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default
--   and only when the pool is not shared by differently-named mobs in other zones.
-- Skipped: xi.hunts, addImmunity Lua, setMobPet, spell/skill-choose, unsupported RES_RANK
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: DARK_SLEEP, LIGHT_SLEEP, SILENCE
    -- Desired immunity mask 17 (SQL only if pool safe + currently 0)
end;

-- LSB also has spell/skill-choose or additional-effect tables — not ported.

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
