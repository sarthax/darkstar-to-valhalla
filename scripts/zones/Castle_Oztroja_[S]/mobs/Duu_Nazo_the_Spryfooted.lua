-----------------------------------
-- Area: Castle Oztroja [S]
--   NM: Duu_Nazo_the_Spryfooted
-----------------------------------
require("scripts/globals/status");

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
    mob:setMobMod(MOBMOD_GIL_MAX, -1);
    mob:setMod(MOD_REGEN, 100);
end;

function onMobDeath(mob, player, isKiller)
end;
