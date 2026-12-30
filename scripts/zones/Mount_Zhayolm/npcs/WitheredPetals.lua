-----------------------------------
-- Area: Mount Zhayolm
-- NPC: WitheredPetals (Withered Petals)
-- !pos 857.153 -14.539 248.601 61
-- Involved: Embers of His Past (LSB ee1f794)
-- NPC id 17027549 → sql/npc_list.sql (script name = npc name)
-----------------------------------
package.loaded["scripts/zones/Mount_Zhayolm/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Mount_Zhayolm/TextIDs");
require("scripts/globals/quests");

local HYDRANGEA = 2729; -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(AHT_URHGAN, EMBERS_OF_HIS_PAST) == QUEST_ACCEPTED
        and player:getVar("EmbersPast_Prog") == 8
        and (VanadielHour() >= 18 or VanadielHour() <= 6)
        and trade:hasItemQty(HYDRANGEA, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(17);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(AHT_URHGAN, EMBERS_OF_HIS_PAST) == QUEST_ACCEPTED
        and player:getVar("EmbersPast_Prog") == 4
        and (VanadielHour() >= 18 or VanadielHour() <= 6)) then
        player:startEvent(16);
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
    if (csid == 16) then
        player:setVar("EmbersPast_Prog", 5);
        player:setPos(141.740, -2, 0, 132, 50); -- Whitegate (LSB)
    elseif (csid == 17) then
        player:tradeComplete();
        -- LSB chains cutscene 18; DSP has no startCutscene — use startEvent
        player:startEvent(18);
    elseif (csid == 18) then
        player:setVar("EmbersPast_Prog", 9);
    end
end;
