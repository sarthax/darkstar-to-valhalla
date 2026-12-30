-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Iruki-Waraki
-- Involved in quest: No Strings Attached
-- Starts/Finishes: The Wayward Automaton, Operation Teatime
-- !pos 101.329 -6.999 -29.042 50
-- Events from LSB ee1f794 Iruki-Waraki.lua (+ PUP AF1/AF2)
-- Existing No Strings Attached flow preserved (CSIDs 0x0103-0x010b).
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/titles");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

local TURBO_ANIMATOR = 17858;
local FLASK_OF_SLEEPING_POTION = 4161;
local CUP_OF_CHAI = 5570;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    -- Operation Teatime: Chai + Sleeping Potion (LSB Iruki-Waraki.lua)
    if (player:getQuestStatus(AHT_URHGAN, OPERATION_TEATIME) == QUEST_ACCEPTED
        and player:getVar("OperationTeaTimeProgress") == 1
        and trade:hasItemQty(FLASK_OF_SLEEPING_POTION, 1)
        and trade:hasItemQty(CUP_OF_CHAI, 1)
        and trade:getItemCount() == 2) then
        player:startEvent(780);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local noStringsAttached = player:getQuestStatus(AHT_URHGAN, NO_STRINGS_ATTACHED);
    local noStringsAttachedProgress = player:getVar("NoStringsAttachedProgress");
    local theWaywardAutomaton = player:getQuestStatus(AHT_URHGAN, THE_WAYWARD_AUTOMATION);
    local theWaywardAutomatonProgress = player:getVar("TheWaywardAutomatonProgress");
    local operationTeaTime = player:getQuestStatus(AHT_URHGAN, OPERATION_TEATIME);
    local operationTeaTimeProgress = player:getVar("OperationTeaTimeProgress");
    local playerLvl = player:getMainLvl();
    local playerJob = player:getMainJob();

    -- No Strings Attached (existing Valhalla flow — unchanged CSIDs)
    if (noStringsAttached == QUEST_ACCEPTED and noStringsAttachedProgress == 1) then
        player:startEvent(0x0104); -- he tells u to get him an automaton
    elseif (noStringsAttached == QUEST_ACCEPTED and noStringsAttachedProgress == 2) then
        player:startEvent(0x0105); -- reminder to get an automaton
    elseif (noStringsAttached == QUEST_ACCEPTED and noStringsAttachedProgress == 6) then
        player:startEvent(0x010a); -- you bring him the automaton

    -- The Wayward Automaton (LSB ee1f794)
    elseif (playerJob == JOBS.PUP and playerLvl >= AF1_QUEST_LEVEL
        and noStringsAttached == QUEST_COMPLETED
        and theWaywardAutomaton == QUEST_AVAILABLE) then
        player:startEvent(774);
    elseif (theWaywardAutomaton == QUEST_ACCEPTED and theWaywardAutomatonProgress == 1) then
        player:startEvent(775); -- reminder: head to Nashmau
    elseif (theWaywardAutomaton == QUEST_ACCEPTED and theWaywardAutomatonProgress == 3) then
        player:startEvent(776); -- tell him you found Automaton
    elseif (theWaywardAutomaton == QUEST_COMPLETED
        and (playerJob ~= JOBS.PUP or playerLvl < AF2_QUEST_LEVEL)
        and operationTeaTime == QUEST_AVAILABLE) then
        player:startEvent(777);

    -- Operation Teatime (LSB ee1f794)
    elseif (playerJob == JOBS.PUP and playerLvl >= AF2_QUEST_LEVEL
        and noStringsAttached == QUEST_COMPLETED
        and theWaywardAutomaton == QUEST_COMPLETED
        and operationTeaTime == QUEST_AVAILABLE) then
        player:startEvent(778);
    elseif (operationTeaTime == QUEST_ACCEPTED and operationTeaTimeProgress == 1) then
        player:startEvent(779); -- Reminds you to get items
    elseif (operationTeaTime == QUEST_ACCEPTED and operationTeaTimeProgress == 2) then
        player:startEvent(781); -- Reminds you to finish in Nashmau / Caedarva
    elseif (operationTeaTime == QUEST_COMPLETED) then
        player:startEvent(777);

    elseif (noStringsAttached == QUEST_COMPLETED) then
        player:startEvent(0x010b); -- asking you how are you doing with your automaton
        -- In case a player completed the quest before unlocking attachments was implemented
        player:unlockAttachment(8224); -- Harlequin Frame
        player:unlockAttachment(8193); -- Harlequin Head
    else
        player:startEvent(0x0103); -- Leave him alone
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
    if (csid == 0x0104) then
        player:setVar("NoStringsAttachedProgress", 2);
    elseif (csid == 0x010a) then
        if (player:getFreeSlotsCount() ~= 0) then
            player:completeQuest(AHT_URHGAN, NO_STRINGS_ATTACHED);
            player:addTitle(PROUD_AUTOMATON_OWNER);
            player:unlockJob(18);
            player:addItem(17859);
            player:messageSpecial(ITEM_OBTAINED, 17859); -- animator
            player:messageSpecial(5699); -- "You can now become a puppetmaster."
            player:setVar("NoStringsAttachedProgress", 0);
            player:setPetName(PETTYPE_AUTOMATON, option + 118);
            player:unlockAttachment(8224); -- Harlequin Frame
            player:unlockAttachment(8193); -- Harlequin Head
        else
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, 17859);
        end
    elseif (csid == 774) then
        player:setVar("TheWaywardAutomatonProgress", 1);
        player:addQuest(AHT_URHGAN, THE_WAYWARD_AUTOMATION);
    elseif (csid == 776) then
        if (player:getFreeSlotsCount() ~= 0) then
            player:completeQuest(AHT_URHGAN, THE_WAYWARD_AUTOMATION);
            player:addItem(TURBO_ANIMATOR);
            player:messageSpecial(ITEM_OBTAINED, TURBO_ANIMATOR);
            player:setVar("TheWaywardAutomatonProgress", 0);
        else
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, TURBO_ANIMATOR);
        end
    elseif (csid == 778) then
        player:setVar("OperationTeaTimeProgress", 1);
        player:addQuest(AHT_URHGAN, OPERATION_TEATIME);
    elseif (csid == 780) then
        player:confirmTrade();
        player:setVar("OperationTeaTimeProgress", 2);
    end
end;
