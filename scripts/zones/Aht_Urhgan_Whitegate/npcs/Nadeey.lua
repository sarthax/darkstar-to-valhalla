-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Nadeey
-- !pos 80 0 55 50 (approx; sql/npc_list)
-- Involved: Soothing Waters (LSB ee1f794)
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

    -- Soothing Waters step (LSB event 896) above default
    if (sootheStatus == QUEST_ACCEPTED and sootheProg == 1) then
        player:startEvent(896);
    else
        player:startEvent(0x00FB); -- existing DSP default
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
    if (csid == 896) then
        player:setVar("SoothingWaters_Prog", 2);
    end
end;
