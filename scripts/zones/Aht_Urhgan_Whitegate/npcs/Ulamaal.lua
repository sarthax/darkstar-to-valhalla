-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC:  Ulamaal
-- Type: Standard NPC
-- !pos 93.512 -7.5 -128.530 50
-- Involved: Vanishing Act; A Taste of Honey (LSB ee1f794)
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local vanishProg = player:getVar("vanishingactCS");
    local tasteStatus = player:getQuestStatus(AHT_URHGAN, A_TASTE_OF_HONEY);
    local tasteStage = player:getVar("TasteOfHoney_Stage");

    if (player:getVar("deliveringTheGoodsCS") == 1) then
       player:startEvent(0x0028);
    elseif (player:getQuestStatus(AHT_URHGAN,VANISHING_ACT) == QUEST_AVAILABLE and player:getQuestStatus(AHT_URHGAN,DELIVERING_THE_GOODS) == QUEST_COMPLETED and player:getVar("VANISHING_ACT_waitJPMidnight") < os.time()) then
       player:startEvent(0x002a);
    elseif (vanishProg == 4 and player:hasKeyItem(RAINBOW_BERRY)) then
       player:startEvent(0x002d);
    elseif (vanishProg >= 2) then
       player:startEvent(0x0036);
    -- A Taste of Honey offer (after Vanishing Act); wait gate from LSB Vanishing_Act complete
    elseif (player:getQuestStatus(AHT_URHGAN, VANISHING_ACT) == QUEST_COMPLETED
        and tasteStatus == QUEST_AVAILABLE) then
        if (player:needToZone() or tasteStage > os.time()) then
            player:startEvent(56);
        else
            player:startEvent(579);
        end
    else
       player:startEvent(0x0035);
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
    if (csid == (0x028)) then
       player:setVar("deliveringTheGoodsCS",2);
    elseif (csid == 0x002a and option == 0) then
        player:addQuest(AHT_URHGAN,VANISHING_ACT);
        player:setVar("vanishingactCS",2);
        player:setVar("VANISHING_ACT_waitJPMidnight",0);
    elseif (csid == 0x002d) then
         if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,2185);
        else
           player:setVar("vanishingactCS",0);
           player:delKeyItem(RAINBOW_BERRY);
           player:addItem(2185,1);
           player:messageSpecial(ITEM_OBTAINED,2185);
           player:completeQuest(AHT_URHGAN,VANISHING_ACT);
           player:needToZone(true);
           -- LSB Vanishing_Act sets Taste Of Honey Stage = now+60
           player:setVar("TasteOfHoney_Stage", os.time() + 60);
        end
    elseif (csid == 579) then
        player:setVar("TasteOfHoney_Stage", 0);
        player:addQuest(AHT_URHGAN, A_TASTE_OF_HONEY);
    end
end;
