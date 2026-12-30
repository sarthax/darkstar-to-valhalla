-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Fari-Wari
-- !pos 80.453 -6.000 -137.707 50
-- Involved: Saga of the Skyserpent; Ode to the Serpents; Fist of the People;
--          Soothing Waters
-- Events/flow → LSB ee1f794 quest scripts
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");
require("scripts/globals/titles");
require("scripts/globals/npc_util");
require("scripts/globals/common");

local IMPERIAL_GOLD_PIECE = 2187; -- sql/item_basic.sql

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
    local odeStatus = player:getQuestStatus(AHT_URHGAN, ODE_TO_THE_SERPENTS);
    local fistStatus = player:getQuestStatus(AHT_URHGAN, FIST_OF_THE_PEOPLE);
    local fistProg = player:getVar("FistOfThePeople_Prog");
    local bowStatus = player:getQuestStatus(AHT_URHGAN, WHEN_THE_BOW_BREAKS);
    local sootheStatus = player:getQuestStatus(AHT_URHGAN, SOOTHING_WATERS);
    local sootheProg = player:getVar("SoothingWaters_Prog");

    -- Active Saga steps (above offers / completed defaults)
    if (sagaStatus == QUEST_ACCEPTED and sagaProg == 0) then
        player:startEvent(829);
    elseif (sagaStatus == QUEST_ACCEPTED and sagaProg == 1) then
        player:startEvent(953);
    elseif (sagaStatus == QUEST_ACCEPTED and sagaProg == 2) then
        if (player:getVar("SagaSkyserpent_Stage") < vanaDay()) then
            player:startEvent(825);
        else
            player:startEvent(833);
        end
    -- Fist of the People mid-step (Ode accepted branch)
    elseif (fistStatus == QUEST_ACCEPTED and fistProg == 0) then
        player:startEvent(884);
    -- Ode to the Serpents (active)
    elseif (odeStatus == QUEST_ACCEPTED) then
        if (bowStatus == QUEST_COMPLETED and fistStatus == QUEST_COMPLETED) then
            player:startEvent(883);
        else
            player:startEvent(891);
        end
    -- Soothing Waters (active; finish CS above mid reminders)
    elseif (sootheStatus == QUEST_ACCEPTED and sootheProg == 4) then
        player:startEvent(897);
    elseif (sootheStatus == QUEST_ACCEPTED) then
        player:startEvent(906);
    -- Offers
    elseif (sagaStatus == QUEST_AVAILABLE) then
        player:startEvent(823);
    elseif (sagaStatus == QUEST_COMPLETED and odeStatus == QUEST_AVAILABLE) then
        player:startEvent(882);
    elseif (odeStatus == QUEST_COMPLETED and sootheStatus == QUEST_AVAILABLE) then
        player:startEvent(894);
    else
        player:startEvent(0x033F); -- 831 default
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
    if (csid == 823) then
        player:addQuest(AHT_URHGAN, SAGA_OF_THE_SKYSERPENT);
        player:setVar("SagaSkyserpent_Prog", 0);
    elseif (csid == 953) then
        -- Warp to Wajaom for CS 12→13 (LSB Saga_of_the_Skyserpent.lua)
        player:setPos(0, 0, 0, 0, 51);
    elseif (csid == 825) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, IMPERIAL_GOLD_PIECE);
        else
            player:addItem(IMPERIAL_GOLD_PIECE);
            player:messageSpecial(ITEM_OBTAINED, IMPERIAL_GOLD_PIECE);
            player:addTitle(SKYSERPENT_AGGRANDIZER);
            player:addCurrency("imperial_standing", 1000);
            player:messageSpecial(BESIEGED_OFFSET);
            player:setVar("SagaSkyserpent_Prog", 0);
            player:setVar("SagaSkyserpent_Stage", 0);
            player:completeQuest(AHT_URHGAN, SAGA_OF_THE_SKYSERPENT);
        end
    elseif (csid == 882) then
        player:addQuest(AHT_URHGAN, ODE_TO_THE_SERPENTS);
        player:addKeyItem(BIYAADAS_LETTER);
        player:messageSpecial(KEYITEM_OBTAINED, BIYAADAS_LETTER);
    elseif (csid == 883) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, IMPERIAL_GOLD_PIECE);
        else
            player:addItem(IMPERIAL_GOLD_PIECE);
            player:messageSpecial(ITEM_OBTAINED, IMPERIAL_GOLD_PIECE);
            player:delKeyItem(BIYAADAS_LETTER);
            player:completeQuest(AHT_URHGAN, ODE_TO_THE_SERPENTS);
        end
    elseif (csid == 884) then
        player:setVar("FistOfThePeople_Prog", 1);
    elseif (csid == 894) then
        -- LSB: option == 0 accepts
        if (option == 0) then
            player:addQuest(AHT_URHGAN, SOOTHING_WATERS);
            player:setVar("SoothingWaters_Prog", 0);
        end
    elseif (csid == 897) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, IMPERIAL_GOLD_PIECE);
        else
            player:addItem(IMPERIAL_GOLD_PIECE);
            player:messageSpecial(ITEM_OBTAINED, IMPERIAL_GOLD_PIECE);
            player:addTitle(SPRINGSERPENT_SENTRY);
            player:addCurrency("imperial_standing", 500);
            player:messageSpecial(BESIEGED_OFFSET);
            player:setVar("SoothingWaters_Prog", 0);
            player:completeQuest(AHT_URHGAN, SOOTHING_WATERS);
        end
    end
end;
