-----------------------------------
-- Area: Quicksand Caves
-- NPC:  ???
-- Involved in Quest: Weaponskill Trials (Annals of Truth)
-- !pos -144.856, 1.935, 446.109
-- Mob id 17629645 from sql/mob_spawn_points.sql; qm coords from sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Quicksand_Caves/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Quicksand_Caves/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/ws_quest");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (wsQuest.onAnnalsQm(player, 17629645, SENSE_OMINOUS_PRESENCE) == false) then
        player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
end;
