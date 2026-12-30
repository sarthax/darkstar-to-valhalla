-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC:  Qutiba
-- Type: Standard NPC
-- !pos 92.341 -7.5 -129.980 50
-- Involved: Vanishing Act; Arts and Crafts (upstream #234/#319); A Taste of Honey (LSB ee1f794)
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/npc_util");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

local POT_OF_WHITE_HONEY = 5562; -- sql/item_basic.sql
local IRMIK_HELVASI = 5572; -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    local tasteStatus = player:getQuestStatus(AHT_URHGAN, A_TASTE_OF_HONEY);

    if (tasteStatus == QUEST_ACCEPTED
        and trade:hasItemQty(POT_OF_WHITE_HONEY, 3)
        and trade:getItemCount() == 3) then
        player:startEvent(580);
    elseif (tasteStatus == QUEST_COMPLETED
        and trade:hasItemQty(POT_OF_WHITE_HONEY, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(581);
    end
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
    elseif (player:getQuestStatus(AHT_URHGAN,DELIVERING_THE_GOODS) == QUEST_COMPLETED and vanishProg == 1) then
       player:startEvent(0x002a);
    elseif (vanishProg == 2) then
       player:startEvent(0x0036);
    elseif (vanishProg == 4 and player:hasKeyItem(RAINBOW_BERRY)) then
       player:startEvent(0x002d);
    elseif (player:getQuestStatus(AHT_URHGAN, ARTS_AND_CRAFTS) == QUEST_ACCEPTED and bit.band(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 4)) == 0) then
       player:startEvent(514);
    -- A Taste of Honey (LSB ee1f794) — below Arts
    elseif (player:getQuestStatus(AHT_URHGAN, VANISHING_ACT) == QUEST_COMPLETED
        and tasteStatus == QUEST_AVAILABLE) then
        if (player:needToZone() or tasteStage > os.time()) then
            player:startEvent(55);
        else
            player:startEvent(579);
        end
    elseif (tasteStatus == QUEST_ACCEPTED) then
        player:startEvent(585);
    elseif (tasteStatus == QUEST_COMPLETED) then
        player:setLocalVar("recipe", 57);
        player:startEvent(57);
    else
       player:startEvent(0x0033);
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    if (csid == 57) then
        local recipe = player:getLocalVar("recipe");
        if (recipe == 57) then
            player:setLocalVar("recipe", 1);
            player:updateEvent(5579, 1, 255, 0, 67108863, 5976652, 4095, 0);
        elseif (recipe == 1) then
            player:setLocalVar("recipe", 2);
            player:updateEvent(4096, 615, 936, 1523, 67108863, 5976652, 4, 0);
        elseif (recipe == 2) then
            player:setLocalVar("recipe", 3);
            player:updateEvent(2214, 2237, 4509, 5568);
        elseif (recipe == 3) then
            player:setLocalVar("recipe", 0);
            player:updateEvent(5575);
        end
    end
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
    elseif (csid == 0x002d) then
         if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,2185);
        else
            player:setVar("vanishingactCS",0);
            player:delKeyItem(RAINBOW_BERRY);
            player:addItem(2185,1);
            player:messageSpecial(ITEM_OBTAINED,2185);
            player:completeQuest(AHT_URHGAN,VANISHING_ACT);
            -- Taste of Honey: zone + short wait before offer (LSB ee1f794)
            player:needToZone(true);
            player:setVar("TasteOfHoney_Stage", os.time() + 60);
        end
    elseif (csid == 514) then
       player:setVar("ArtsAndCrafts_Prog", bit.bor(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 4)));
    elseif (csid == 579) then
        player:setVar("TasteOfHoney_Stage", 0);
        player:addQuest(AHT_URHGAN, A_TASTE_OF_HONEY);
    elseif (csid == 580) then
        if (npcUtil.giveItem(player, IRMIK_HELVASI)) then
            player:tradeComplete();
            player:completeQuest(AHT_URHGAN, A_TASTE_OF_HONEY);
        end
    elseif (csid == 581) then
        player:tradeComplete();
    end
end;
