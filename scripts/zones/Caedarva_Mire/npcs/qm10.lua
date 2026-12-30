-----------------------------------
-- Area: Caedarva Mire
-- NPC: ??? (qm10)
-- Involved in quest: Operation Teatime
-- !pos 473.271 -31.778 75.525 79
-- NPC id 17101326 from sql/npc_list.sql
-- Events / flow from LSB ee1f794 qm10.lua
-- Reward item 15602 Puppetry Churidars from LSB item enum / sql
-----------------------------------
package.loaded["scripts/zones/Caedarva_Mire/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Caedarva_Mire/TextIDs");

local PUPPETRY_CHURIDARS = 15602;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local operationTeaTime = player:getQuestStatus(AHT_URHGAN, OPERATION_TEATIME);
    local operationTeaTimeProgress = player:getVar("OperationTeaTimeProgress");

    if (operationTeaTime == QUEST_ACCEPTED and operationTeaTimeProgress == 3) then
        player:startEvent(15);
    else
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
    if (csid == 15) then
        if (player:getFreeSlotsCount() ~= 0) then
            player:completeQuest(AHT_URHGAN, OPERATION_TEATIME);
            player:addItem(PUPPETRY_CHURIDARS);
            player:messageSpecial(ITEM_OBTAINED, PUPPETRY_CHURIDARS);
            player:setVar("OperationTeaTimeProgress", 0);
        else
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, PUPPETRY_CHURIDARS);
        end
    end
end;
