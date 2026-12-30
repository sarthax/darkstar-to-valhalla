-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC:  Dabhuh
-- Starts and Finishes: Such Sweet Sorrow
-- !pos 97.939 0 -91.530 50
-- Events from LSB ee1f794 Such_Sweet_Sorrow.lua
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

local MERROW_SCALE = 2146;
local MERROW_NO_17_LOCKET = 15518;
local CAEDARVA_MIRE = 79;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    local status = player:getQuestStatus(AHT_URHGAN, SUCH_SWEET_SORROW);
    if (status == QUEST_ACCEPTED
        and trade:hasItemQty(MERROW_SCALE, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(583);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(AHT_URHGAN, SUCH_SWEET_SORROW);

    if (status == QUEST_AVAILABLE and player:getVar("SuchSweet_Option") == 0) then
        player:startEvent(582);
    elseif (status == QUEST_ACCEPTED or status == QUEST_COMPLETED) then
        player:startEvent(584);
    else
        player:startEvent(584);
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
    if (csid == 582) then
        player:setVar("SuchSweet_Option", 1);
        player:setPos(43.493, 5.325, -699.828, 90, CAEDARVA_MIRE);
    elseif (csid == 583) then
        if (npcUtil.giveItem(player, MERROW_NO_17_LOCKET)) then
            player:confirmTrade();
            player:completeQuest(AHT_URHGAN, SUCH_SWEET_SORROW);
        end
    end
end;
