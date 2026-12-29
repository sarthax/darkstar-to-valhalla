-----------------------------------
-- Area: Western Altepa Desert
--  MOB: Maharaja
-- Involved in Quest: Weaponskill Trials (Annals of Truth)
-- Mob id 17289656 from sql/mob_spawn_points.sql
-----------------------------------
require("scripts/globals/keyitems");
require("scripts/globals/ws_quest");

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    wsQuest.onAnnalsNmDeath(mob, player);
end;
