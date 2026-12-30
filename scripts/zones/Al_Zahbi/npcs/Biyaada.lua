-----------------------------------
-- Area: Al Zahbi
--  NPC: Biyaada
-- Type: Rughadjeen's Attendant
-- !pos -65.802 -6.999 69.273 48
-- Involved: Saga of the Skyserpent (LSB ee1f794)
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
    local sagaStatus = player:getQuestStatus(AHT_URHGAN, SAGA_OF_THE_SKYSERPENT);
    local sagaProg = player:getVar("SagaSkyserpent_Prog");

    -- Active Saga dialogs above default
    if (sagaStatus == QUEST_ACCEPTED and sagaProg == 2) then
        player:startEvent(279);
    elseif (sagaStatus == QUEST_ACCEPTED and (sagaProg == 0 or sagaProg == 1)) then
        player:startEvent(278);
    else
        player:startEvent(0x00fa); -- 250 default (LSB DefaultActions)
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
end;
