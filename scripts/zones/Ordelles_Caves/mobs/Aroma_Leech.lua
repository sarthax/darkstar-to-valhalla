-----------------------------------
-- Area: Ordelles Caves
--  Mob: Aroma Leech
-- Ported from LSB ee1f794
-- IDLE_DESPAWN only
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
