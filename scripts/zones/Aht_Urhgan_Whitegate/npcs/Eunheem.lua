-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Eunheem
-- !pos -56.445 0.000 -3.241 50
-- Involved: Soothing Waters (LSB ee1f794)
-- NPC id 16982113 → sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");
require("scripts/globals/quests");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local sootheStatus = player:getQuestStatus(AHT_URHGAN, SOOTHING_WATERS);
    local sootheProg = player:getVar("SoothingWaters_Prog");

    if (sootheStatus == QUEST_ACCEPTED and sootheProg == 0) then
        player:startEvent(895);
    elseif (sootheStatus == QUEST_ACCEPTED) then
        player:startEvent(907);
    elseif (sootheStatus == QUEST_COMPLETED) then
        player:startEvent(285); -- LSB Soothing_Waters.lua completed replaceEvent
    else
        -- TODO(ID needs Claude lookup): Eunheem default CSID (no prior DSP script / no LSB default)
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
    if (csid == 895) then
        player:setVar("SoothingWaters_Prog", 1);
    end
end;
