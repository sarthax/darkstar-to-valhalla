-----------------------------------
-- Area: Al Zahbi
--  NPC: Gaweesh
-- Type: Najelith's Attendant
-- !pos -64.537 -8 37.928 48
-- Involved: When the Bow Breaks (LSB ee1f794)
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
    local odeStatus = player:getQuestStatus(AHT_URHGAN, ODE_TO_THE_SERPENTS);
    local bowStatus = player:getQuestStatus(AHT_URHGAN, WHEN_THE_BOW_BREAKS);

    -- Offer while Ode is accepted and Bow not started (LSB When_the_Bow_Breaks.lua)
    if (odeStatus == QUEST_ACCEPTED and bowStatus == QUEST_AVAILABLE) then
        player:startEvent(280);
    else
        player:startEvent(0x0102); -- 258 default (LSB DefaultActions)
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
    if (csid == 280) then
        player:addQuest(AHT_URHGAN, WHEN_THE_BOW_BREAKS);
    end
end;
