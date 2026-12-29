-----------------------------------
-- Area: Ifrits Cauldron
--   NM: Bomb Princess
-- Ported from LSB ee1f794: EXP/GIL_BONUS -100, NO_DROPS, REGAIN 100.
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 900);
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
    mob:setMobMod(MOBMOD_GIL_BONUS, -100);
    mob:setMobMod(MOBMOD_NO_DROPS, 1);
    mob:setMod(MOD_REGAIN, 100);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
