-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Saliyahf
-- Involved: Striking a Balance (LSB ee1f794)
-- !pos -59.923 0.000 64.855 50
-- NPC id 16982275 → sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");
require("scripts/globals/quests");

local IMPERIAL_BRONZE_PIECE = 2184; -- sql/item_basic.sql / LSB item enum

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(AHT_URHGAN, STRIKING_A_BALANCE);
    local prog = player:getVar("StrikingBalance_Prog");
    local option = player:getVar("StrikingBalance_Option");

    if (status == QUEST_AVAILABLE) then
        player:startEvent(686);
    elseif (status == QUEST_ACCEPTED and (prog == 0 or prog == 1)) then
        player:startEvent(687);
    elseif (status == QUEST_ACCEPTED and (prog == 2 or prog == 3)) then
        if (option == 0) then
            player:startEvent(692);
        else
            player:startEvent(693);
        end
    elseif (status == QUEST_ACCEPTED and prog == 5) then
        player:startEvent(696);
    else
        player:startEvent(0x02BA);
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
    if (csid == 686) then
        player:setVar("StrikingBalance_Option", 0);
        player:addQuest(AHT_URHGAN, STRIKING_A_BALANCE);
    elseif (csid == 692) then
        player:setVar("StrikingBalance_Option", 1);
    elseif (csid == 696) then
        if (player:getFreeSlotsCount() < 1) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, IMPERIAL_BRONZE_PIECE);
        else
            player:setVar("StrikingBalance_Prog", 0);
            player:setVar("StrikingBalance_Option", 0);
            player:addItem(IMPERIAL_BRONZE_PIECE, 3);
            player:messageSpecial(ITEM_OBTAINEDX, IMPERIAL_BRONZE_PIECE, 3);
            player:completeQuest(AHT_URHGAN, STRIKING_A_BALANCE);
        end
    end
end;
