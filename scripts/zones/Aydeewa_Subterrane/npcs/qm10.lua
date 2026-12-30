-----------------------------------
-- Area: Aydeewa Subterrane
-- NPC: qm10
-- !pos 351.965 1.813 376.754 68
-- Involved: Soothing Waters — trade Tuft of Colorful Hair (LSB ee1f794)
-- NPC id 17056457 → sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Aydeewa_Subterrane/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Aydeewa_Subterrane/TextIDs");
require("scripts/globals/quests");

local TUFT_OF_COLORFUL_HAIR = 2463; -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(AHT_URHGAN, SOOTHING_WATERS) == QUEST_ACCEPTED
        and player:getVar("SoothingWaters_Prog") == 3
        and trade:hasItemQty(TUFT_OF_COLORFUL_HAIR, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(34);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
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
    if (csid == 34) then
        player:tradeComplete();
        player:setVar("SoothingWaters_Prog", 4);
    end
end;
