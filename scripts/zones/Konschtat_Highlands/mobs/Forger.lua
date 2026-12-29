-----------------------------------
-- Area: Konschtat Highlands
--   NM: Forger
-- Ported from LSB ee1f794 scripts/zones/Konschtat_Highlands/mobs/Forger.lua
-- Immunities: DB-only in DSP; slice SQL only fills immunity/cmbDmgMult when still 0/default.
-- Skipped: xi.hunts, addImmunity Lua, skill-choose (Berserk Bomb only)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
    -- LSB immunities: STUN, SILENCE, LIGHT_SLEEP, DARK_SLEEP, TERROR, PETRIFY
    -- No DSP IMMUNITY bit for: TERROR, PETRIFY
    -- SQL immunity fill only if pool currently 0 (desired mask 25)
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_DOUBLE_ATTACK, 0);
    mob:setMod(MOD_DMG, 75); -- Takes x1.75 damage (Valhalla MOD_DMG is /100)
    -- LSB BASE_DAMAGE_MULTIPLIER 175 -> cmbDmgMult SQL if default 100
end;

-- LSB also has skill-choose (Berserk Bomb only) — not ported.

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module; skipped.
end;
