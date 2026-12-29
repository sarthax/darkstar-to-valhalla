-----------------------------------
-- Area: Kuftal Tunnel
--   NM: Kettenkaefer (spawn name KettenKaefer)
-- Ported from LSB ee1f794: EXP_BONUS -100.
-- Combined with feat/quests-ws-2 (#233): wsQuest Annals of Truth death callback.
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/keyitems");
require("scripts/globals/ws_quest");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    wsQuest.onAnnalsNmDeath(mob, player);
end;
