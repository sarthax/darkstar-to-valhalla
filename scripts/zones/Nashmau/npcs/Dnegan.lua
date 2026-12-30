-----------------------------------
-- Area: Nashmau
-- NPC: Dnegan
-- Involved in quest: The Wayward Automaton, Operation Teatime
-- !pos 29.89 -6 55.83 53
-- Events from LSB ee1f794 Dnegan.lua
-- Default dialog CS 288 (= 0x0120) preserved.
-- Day-gate uses VanadielDayOfTheYear() (Valhalla idiom; LSB VanadielUniqueDay has no binding).
-- Progress var unified to OperationTeaTimeProgress (Iruki spelling; LSB Dnegan used Teatime typo).
-----------------------------------
package.loaded["scripts/zones/Nashmau/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Nashmau/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local theWaywardAutomaton = player:getQuestStatus(AHT_URHGAN, THE_WAYWARD_AUTOMATION);
    local theWaywardAutomatonProgress = player:getVar("TheWaywardAutomatonProgress");
    local operationTeaTimeProgress = player:getVar("OperationTeaTimeProgress");

    -- The Wayward Automaton
    if (theWaywardAutomaton == QUEST_ACCEPTED and theWaywardAutomatonProgress == 1) then
        player:startEvent(289); -- tells you to go Caedarva Mire
    elseif (theWaywardAutomatonProgress == 2) then
        player:startEvent(289); -- Hint to go to Caedarva Mire

    -- Operation Teatime (invite Yafahb / wait a Vana'diel day)
    elseif (operationTeaTimeProgress == 2
        and player:getVar("OTT_DayWait") ~= VanadielDayOfTheYear()) then
        player:startEvent(290); -- CS for Chai
    else
        player:startEvent(288);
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
    if (csid == 289) then
        player:setVar("TheWaywardAutomatonProgress", 2);
    elseif (csid == 290 and option == 0) then
        -- Declined / wrong choice: wait another day (LSB OTT_DayWait)
        player:setVar("OTT_DayWait", VanadielDayOfTheYear());
    elseif (csid == 290 and option == 1) then
        player:setVar("OperationTeaTimeProgress", 3);
        player:setVar("OTT_DayWait", 0);
    end
end;
