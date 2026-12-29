-----------------------------------
-- Area: Bostaunieux Oubliette
-- NPC:  ???
-- Involved in Quest: Weaponskill Trials (Annals of Truth)
-- !pos 20.0, 17.0, -140.0
-- Mob id 17461479 from sql/mob_spawn_points.sql; qm coords from sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Bostaunieux_Oubliette/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Bostaunieux_Oubliette/TextIDs");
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
    if (wsQuest.onAnnalsQm(player, 17461479, SENSE_OMINOUS_PRESENCE) == false) then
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
