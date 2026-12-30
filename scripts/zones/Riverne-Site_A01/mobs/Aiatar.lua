-----------------------------------
-- Area: Riverne - Site A01
--  Mob: Aiatar
-- Ported from LSB ee1f794
-- Skipped: BASE_DAMAGE_MULTIPLIER (no DSP mobmod; never edit existing pool rows)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
