-----------------------------------
-- Area: Wajaom Woodlands
-- NPC:  Leypoint
-- Teleport point, Quest -- NAVIGATING THE UNFRIENDLY SEAS RELATED --
-- Fist of the People (LSB ee1f794) — trade RUSTY_MEDAL
-- !pos -200.027 -8.500 80.058 51
-----------------------------------
package.loaded["scripts/zones/Wajaom_Woodlands/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Wajaom_Woodlands/TextIDs");
require("scripts/globals/settings");
require("scripts/globals/quests");
require("scripts/globals/titles");

local RUSTY_MEDAL = 2461; -- sql/item_basic.sql / LSB item enum

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    if (player:getQuestStatus(AHT_URHGAN,OLDUUM) == QUEST_COMPLETED and player:hasItem(15769) == false) then
        if (trade:hasItemQty(2217,1) and trade:getItemCount() == 1) then -- Trade Lightning Band
            player:tradeComplete(); -- Trade Complete
            player:addItem(15769); -- Receive Olduum Ring
            player:messageSpecial(ITEM_OBTAINED,15769); -- Message for Receiving Ring
            return;
        end
    end

    if (player:getQuestStatus(AHT_URHGAN,NAVIGATING_THE_UNFRIENDLY_SEAS) == QUEST_ACCEPTED and player:getVar("NavigatingtheUnfriendlySeas") == 2) then
        if (trade:hasItemQty(2341,1) and trade:getItemCount() == 1) then -- Trade Hydrogauge
            player:messageSpecial(PLACE_HYDROGAUGE,2341); -- You set the <item> in the trench.
            player:tradeComplete(); --Trade Complete
            player:setVar("NavigatingtheUnfriendlySeas",3)
            player:setVar("Leypoint_waitJTime",getMidnight()); -- Time Set for 1 day real life time.
            printf("Midnight: %u",getMidnight());
            printf("Os: %u",os.time());
            return;
        end
    end

    -- Fist of the People (active Prog==1); keep below Navigating/Olduum
    if (player:getQuestStatus(AHT_URHGAN, FIST_OF_THE_PEOPLE) == QUEST_ACCEPTED
        and player:getVar("FistOfThePeople_Prog") == 1
        and trade:hasItemQty(RUSTY_MEDAL, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(511);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    if (player:getQuestStatus(AHT_URHGAN,NAVIGATING_THE_UNFRIENDLY_SEAS) == QUEST_ACCEPTED and player:getVar("NavigatingtheUnfriendlySeas") == 3) then
        if (player:getVar("Leypoint_waitJTime") <= os.time()) then
            player:startEvent(0x01FC);
            player:setVar("NavigatingtheUnfriendlySeas",4);   -- play cs for having waited enough time
        else
            player:messageSpecial(ENIGMATIC_LIGHT,2341);    -- play cs for not waiting long enough
        end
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
    if (csid == 511) then
        player:tradeComplete();
        player:addTitle(STONESERPENT_SHOCKTROOPER);
        player:addCurrency("imperial_standing", 500);
        player:messageSpecial(INCREASED_STANDING);
        player:setVar("FistOfThePeople_Prog", 0);
        player:completeQuest(AHT_URHGAN, FIST_OF_THE_PEOPLE);
    end
end;
