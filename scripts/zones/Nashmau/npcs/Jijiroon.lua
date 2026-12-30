-----------------------------------
-- Area: Nashmau
-- NPC: Jijiroon
-- Involved: The Die is Cast (LSB ee1f794)
-----------------------------------
package.loaded["scripts/zones/Nashmau/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Nashmau/TextIDs");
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
    if (player:getQuestStatus(AHT_URHGAN, THE_DIE_IS_CAST) == QUEST_ACCEPTED
        and player:getVar("DieIsCast_Prog") == 1) then
        player:startEvent(245);
    else
        player:startEvent(0x0001);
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
    if (csid == 245) then
        player:setVar("DieIsCast_Prog", 2);
    end
end;
