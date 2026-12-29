-----------------------------------
-- Area: Ghelsba Outpost
--   NM: Fodderchief Vokdek
-- Ported from LSB ee1f794: EXP_BONUS -100, SUPERLINK 17350662
-----------------------------------
require("scripts/globals/status");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
    mob:setMobMod(MOBMOD_GIL_MAX, -1);
    mob:setMobMod(MOBMOD_SUPERLINK, 17350662);
end;

function onMobDeath(mob, player, isKiller)
end;
