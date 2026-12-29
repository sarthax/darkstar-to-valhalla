-----------------------------------
-- Area: Waughroon Shrine
--   NM: Flayer Franz
-- Ported from LSB ee1f794 (BCNM: The Worm's Turn)
-- Skipped: draw_in mixin (LSB), addImmunity Lua, spell-choose, xi.hunts
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    -- LSB immunities: LIGHT_SLEEP, DARK_SLEEP, SILENCE — DB-only in DSP
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_STANDBACK_COOL, 0);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 27);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
