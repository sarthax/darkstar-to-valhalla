-----------------------------------
--  Area: Nashmau
--  NPC:  Ququroon
--  Type: Standard NPC
--  Starts and Finishes: Cook-a-roon; Involved in Rat Race
-- !pos -2.400 -1 66.824 53
-- Cook-a-roon events 241-244 from LSB ee1f794 Cook-a-roon.lua
-----------------------------------
package.loaded["scripts/zones/Nashmau/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/globals/settings");
require("scripts/globals/npc_util");
require("scripts/zones/Nashmau/TextIDs");

local AHTAPOT = 5455;
local ISTAKOZ = 5453;
local ISTAVRIT = 5136;
local ISTIRIDYE = 5456;
local MERCANBALIGI = 5454;
local BOWL_OF_NASHMAU_STEW = 5595;

local function hasCookFishTrade(trade)
    return trade:hasItemQty(AHTAPOT, 1)
        and trade:hasItemQty(ISTAKOZ, 1)
        and trade:hasItemQty(ISTAVRIT, 1)
        and trade:hasItemQty(ISTIRIDYE, 1)
        and trade:hasItemQty(MERCANBALIGI, 1)
        and trade:getItemCount() == 5;
end;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    local cookStatus = player:getQuestStatus(AHT_URHGAN, COOK_A_ROON);

    -- Rat Race fish turn-in wins over Cook-a-roon (same items)
    if (player:getQuestStatus(AHT_URHGAN, RAT_RACE) == QUEST_ACCEPTED and player:getVar("ratraceCS") == 4) then
        if (hasCookFishTrade(trade)) then
            player:startEvent(0x0136);
        end
        return;
    end

    if ((cookStatus == QUEST_ACCEPTED or cookStatus == QUEST_COMPLETED) and hasCookFishTrade(trade)) then
        local prog = math.random(2, 3);
        player:setVar("CookARoon_Prog", prog);
        player:startEvent(243, 0, 0, 0, 0, 0, 0, 0, prog);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local ratRaceProg = player:getVar("ratraceCS");
    local cookStatus = player:getQuestStatus(AHT_URHGAN, COOK_A_ROON);

    -- Active Rat Race steps first; Cook-a-roon above completed Rat Race default
    if (ratRaceProg == 3) then
       player:startEvent(0x0135);
    elseif (ratRaceProg == 4) then
       player:startEvent(0x00f2);
    elseif (cookStatus == QUEST_AVAILABLE) then
        player:startEvent(241);
    elseif (cookStatus == QUEST_ACCEPTED) then
        player:startEvent(242);
    elseif (cookStatus == QUEST_COMPLETED) then
        player:startEvent(244);
    elseif (ratRaceProg >= 5) then
       player:startEvent(0x013b);
    else
       player:startEvent(0x00f1);
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- Repeatable Cook-a-roon reward after completion uses update path in LSB;
    -- DSP delivers reward in onEventFinish for both first clear and repeats.
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    if (csid == 0x0135) then
       player:setVar("ratraceCS",4);
    elseif (csid == 0x0136) then
        if (player:getFreeSlotsCount() < 1) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, BOWL_OF_NASHMAU_STEW);
        else
            player:tradeComplete();
            player:addItem(BOWL_OF_NASHMAU_STEW);
            player:messageSpecial(ITEM_OBTAINED, BOWL_OF_NASHMAU_STEW);
            player:setVar("ratraceCS",5);
        end
    elseif (csid == 241 and option == 1) then
        player:addQuest(AHT_URHGAN, COOK_A_ROON);
    elseif (csid == 243) then
        local prog = player:getVar("CookARoon_Prog");
        local status = player:getQuestStatus(AHT_URHGAN, COOK_A_ROON);

        if (prog == 2) then
            if (npcUtil.giveItem(player, BOWL_OF_NASHMAU_STEW) == false) then
                return;
            end
        end

        player:confirmTrade();
        player:setVar("CookARoon_Prog", 0);
        if (status == QUEST_ACCEPTED) then
            player:completeQuest(AHT_URHGAN, COOK_A_ROON);
        end
    end
end;
