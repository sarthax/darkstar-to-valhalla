-----------------------------------
-- Area: Alzadaal Undersea Ruins
--  Mob: Ob
-- Ported from LSB ee1f794
-- Skipped: rage mixin, addImmunity
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 300);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
