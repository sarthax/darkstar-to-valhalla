-----------------------------------
-- Area: Castle Oztroja [S]
-- NPC: _qm0
-- !pos -140.572 0.054 -9.223 99
-- Involved: The Lost Book — LYNX_PELT (LSB ee1f794)
-- NPC id 17183562 → sql/npc_list.sql (zone bits 99)
-----------------------------------
package.loaded["scripts/zones/Castle_Oztroja_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Castle_Oztroja_[S]/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(CRYSTAL_WAR, THE_LOST_BOOK) == QUEST_ACCEPTED
        and player:getVar("LostBook_Prog") == 4
        and player:hasKeyItem(LYNX_PELT) == false) then
        player:addKeyItem(LYNX_PELT);
        player:messageSpecial(KEYITEM_OBTAINED, LYNX_PELT);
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
