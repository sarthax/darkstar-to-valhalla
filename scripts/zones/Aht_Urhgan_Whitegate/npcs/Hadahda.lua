-----------------------------------
--  Area: Aht Urhgan Whitegate
--  NPC:  Hadahda
--  Starts and Finishes: Arts and Crafts
-- !pos -112.029 -6.999 -66.114 50
-- Events from LSB ee1f794 Arts_and_Crafts.lua
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

local BOWL_OF_SUTLAC = 5577;
local IMPERIAL_BRONZE_PIECE = 2184;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(AHT_URHGAN, ARTS_AND_CRAFTS) == QUEST_ACCEPTED
        and player:getVar("ArtsAndCrafts_Stage") == 1
        and trade:hasItemQty(BOWL_OF_SUTLAC, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(573);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(AHT_URHGAN, ARTS_AND_CRAFTS);
    local prog = player:getVar("ArtsAndCrafts_Prog");

    if (status == QUEST_AVAILABLE) then
        player:startEvent(508);
    elseif (status == QUEST_ACCEPTED) then
        -- bits 1..7 set => 127
        if (prog == 127) then
            player:startEvent(517);
        else
            player:startEvent(509);
        end
    else
        player:startEvent(0x0206);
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
    if (csid == 508 and option == 1) then
        player:addQuest(AHT_URHGAN, ARTS_AND_CRAFTS);
    elseif (csid == 517) then
        if (npcUtil.giveItem(player, BOWL_OF_SUTLAC)) then
            player:setVar("ArtsAndCrafts_Prog", 0);
            player:setVar("ArtsAndCrafts_Stage", 1);
        end
    elseif (csid == 573) then
        if (npcUtil.giveItem(player, IMPERIAL_BRONZE_PIECE)) then
            player:confirmTrade();
            player:setVar("ArtsAndCrafts_Stage", 0);
            player:completeQuest(AHT_URHGAN, ARTS_AND_CRAFTS);
        end
    end
end;
