-----------------------------------
-- Area: Windurst Waters (S)
-- NPC: Door_Optistery
-- !pos -56.952 -6.249 92.029 94
-- Involved: The Lost Book (LSB ee1f794)
-- NPC id 17162701 → sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Windurst_Waters_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Windurst_Waters_[S]/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");
require("scripts/globals/common");

local SHEET_OF_VELLUM = 2550; -- sql/item_basic.sql
local SCROLL_OF_RETRACE = 4873; -- sql/item_basic.sql / LSB reward

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(CRYSTAL_WAR, THE_LOST_BOOK) == QUEST_ACCEPTED
        and player:getVar("LostBook_Prog") == 4
        and player:hasKeyItem(LYNX_PELT)
        and trade:hasItemQty(SHEET_OF_VELLUM, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(146);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local lostStatus = player:getQuestStatus(CRYSTAL_WAR, THE_LOST_BOOK);
    local prog = player:getVar("LostBook_Prog");

    if (lostStatus == QUEST_ACCEPTED and prog == 3) then
        player:startEvent(145);
    elseif (lostStatus == QUEST_ACCEPTED and prog == 5
        and player:getVar("LostBook_Timer") <= vanaDay()) then
        player:startEvent(147);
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
    if (csid == 145) then
        player:delKeyItem(LEATHERBOUND_BOOK);
        player:setVar("LostBook_Prog", 4);
    elseif (csid == 146) then
        player:tradeComplete();
        player:delKeyItem(LYNX_PELT);
        player:setVar("LostBook_Prog", 5);
        -- LSB VanadielUniqueDay()+1 → DSP vanaDay()+1
        player:setVar("LostBook_Timer", vanaDay() + 1);
    elseif (csid == 147) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, SCROLL_OF_RETRACE);
        else
            player:addItem(SCROLL_OF_RETRACE);
            player:messageSpecial(ITEM_OBTAINED, SCROLL_OF_RETRACE);
            player:setVar("LostBook_Prog", 0);
            player:setVar("LostBook_Timer", 0);
            player:completeQuest(CRYSTAL_WAR, THE_LOST_BOOK);
        end
    end
end;
