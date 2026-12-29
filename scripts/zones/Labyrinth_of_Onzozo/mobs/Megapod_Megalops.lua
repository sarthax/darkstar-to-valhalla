-----------------------------------
-- Area: Labyrinth of Onzozo
--  MOB: Megapod Megalops
-- Involved in Quest: Weaponskill Trials (Annals of Truth)
-- Mob id 17649861 from sql/mob_spawn_points.sql
-----------------------------------
require("scripts/globals/keyitems");
require("scripts/globals/ws_quest");

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    wsQuest.onAnnalsNmDeath(mob, player);
end;
