-----------------------------------
-- Area: The Eldieme Necropolis [S]
-- NPC:  Gravestone
-- Involved in: Lost in Translocation
-- !pos 254.428 -32.999 20.001 175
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
        and player:hasKeyItem(MIDDLE_MAP_PIECE) == false) then
        player:startEvent(4);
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
    if (csid == 4) then
        npcUtil.giveKeyItem(player, MIDDLE_MAP_PIECE);
    end
end;
