-----------------------------------
-- Area: Abyssea-La_Theine
--  Mob: Crepuscule Puk
-- Ported from LSB ee1f794
-- Skipped: families/puk mixin (not on main); WIND_ABSORB 100 from LSB
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMod(MOD_WIND_ABSORB, 100);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
