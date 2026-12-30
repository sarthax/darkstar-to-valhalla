-----------------------------------
-- Area: The Eldieme Necropolis [S]
-- NPC:  Erik
-- Involved in: Lost in Translocation
-- !pos 258.643 -33.249 99.901 175
-- Events from LSB ee1f794 Lost_in_Translocation.lua
-----------------------------------
package.loaded["scripts/zones/The_Eldieme_Necropolis_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/The_Eldieme_Necropolis_[S]/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(CRYSTAL_WAR, LOST_IN_TRANSLOCATION) == QUEST_ACCEPTED
        and player:hasKeyItem(LEFT_MAP_PIECE) == false) then
        player:startEvent(3);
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
    if (csid == 3) then
        npcUtil.giveKeyItem(player, LEFT_MAP_PIECE);
    end
end;
