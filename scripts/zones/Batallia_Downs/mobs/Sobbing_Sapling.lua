-----------------------------------
-- Area: Batallia Downs
--  Mob: Sobbing Sapling
-- Ported from LSB ee1f794
-- Weeping Willow add; IDLE_DESPAWN 600
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 600);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
