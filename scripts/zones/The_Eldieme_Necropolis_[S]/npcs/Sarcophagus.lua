-----------------------------------
-- Area: The Eldieme Necropolis [S]
-- NPC:  Sarcophagus
-- Involved in: Lost in Translocation (npc 17494718 at 336.594 -33.500 -56.728)
-- A second Sarcophagus (17494754) shares this script name; only the map-quest id gives the KI.
-- Events from LSB ee1f794 Lost_in_Translocation.lua (Sarcophagus_map_quest)
-----------------------------------
package.loaded["scripts/zones/The_Eldieme_Necropolis_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/The_Eldieme_Necropolis_[S]/TextIDs");

local MAP_QUEST_SARCOPHAGUS = 17494718;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (npc:getID() == MAP_QUEST_SARCOPHAGUS
        and player:getQuestStatus(CRYSTAL_WAR, LOST_IN_TRANSLOCATION) == QUEST_ACCEPTED
        and player:hasKeyItem(RIGHT_MAP_PIECE) == false) then
        player:startEvent(5);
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
    if (csid == 5) then
        npcUtil.giveKeyItem(player, RIGHT_MAP_PIECE);
    end
end;
