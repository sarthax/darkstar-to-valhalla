-----------------------------------
-- Area: Al Zahbi
--  NPC: Mihli Aliapoh
-- Type: Waterserpent General
-- !pos -22.615 -7 78.907 48
-- Involved: Soothing Waters (LSB ee1f794)
-----------------------------------
package.loaded["scripts/zones/Al_Zahbi/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Al_Zahbi/TextIDs");
require("scripts/globals/quests");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local sootheStatus = player:getQuestStatus(AHT_URHGAN, SOOTHING_WATERS);
    local sootheProg = player:getVar("SoothingWaters_Prog");

    if (sootheStatus == QUEST_ACCEPTED and sootheProg == 2) then
        player:startEvent(289);
    elseif (sootheStatus == QUEST_COMPLETED) then
        player:startEvent(286); -- LSB completed replaceEvent
    else
        player:startEvent(0x010b); -- existing DSP default
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
    if (csid == 289) then
        player:setVar("SoothingWaters_Prog", 3);
    end
end;
