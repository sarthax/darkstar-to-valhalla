-----------------------------------
-- Area: Al Zahbi
--  NPC: Talhaal
-- Type: Zazarg's Attendant
-- !pos -35.897 -7 107.160 48
-- Involved: Fist of the People (LSB ee1f794)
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
    local fistStatus = player:getQuestStatus(AHT_URHGAN, FIST_OF_THE_PEOPLE);

    -- Offer while Ode is accepted and Fist not started (LSB Fist_of_the_People.lua)
    if (odeStatus == QUEST_ACCEPTED and fistStatus == QUEST_AVAILABLE) then
        player:startEvent(282);
    else
        player:startEvent(0x0100); -- 256 default (LSB DefaultActions)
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
    if (csid == 282) then
        player:addQuest(AHT_URHGAN, FIST_OF_THE_PEOPLE);
        player:setVar("FistOfThePeople_Prog", 0);
    end
end;
