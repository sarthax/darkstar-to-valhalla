-----------------------------------
-- Area: Middle Delkfutt's Tower
--   NM: Eurytos
-- Ported from LSB ee1f794 scripts/zones/Middle_Delkfutts_Tower/mobs/Eurytos.lua
-- Pool 1262 is shared (incl. Jugner Forest [S] Eurytos) — do NOT SET mob_pools.immunity.
-- Script-side resist stand-in for LSB SILENCE / LIGHT_SLEEP / DARK_SLEEP (no Lua addImmunity).
-- Skipped: xi.hunts, TERROR immunity bit, JobSpecialMix (EES not in mixin)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- Soft stand-in for shared-pool immunities (true IMMUNITY bits are DB-only)
    mob:addMod(MOD_SILENCERES, 100);
    mob:addMod(MOD_SLEEPRES, 100);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- LSB: xi.hunts.checkHunt — no hunts module in this tree; skipped.
end;
