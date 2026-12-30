-----------------------------------
-- Area: North_Gustaberg
--  Mob: Huge Hornet
-- Ported from LSB ee1f794
-- Skipped: EXP_LVL_MOD (no DSP mod)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMod(MOD_ATT, 1);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
