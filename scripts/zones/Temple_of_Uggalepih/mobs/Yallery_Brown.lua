-----------------------------------
-- Area: Temple of Uggalepih
--   NM: Yallery Brown
-- Ported from LSB ee1f794: EXP_BONUS -100.
-- Combined with feat/quests-ws-2 (#233): wsQuest Annals of Truth death callback.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/keyitems");
require("scripts/globals/ws_quest");

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

function onMobDeath(mob, player, isKiller)
    wsQuest.onAnnalsNmDeath(mob, player);
end;
