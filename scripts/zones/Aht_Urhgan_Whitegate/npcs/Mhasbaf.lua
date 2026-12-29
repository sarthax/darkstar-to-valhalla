-----------------------------------
--  Area: Aht Urhgan Whitegate
--  NPC:  Mhasbaf
--  Type: Standard NPC
-- !pos 54.701 -6.999 11.387 50
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(AHT_URHGAN, ARTS_AND_CRAFTS) == QUEST_ACCEPTED and bit.band(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 0)) == 0) then
        player:startEvent(510);
    else
        player:startEvent(0x021e);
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
    if (csid == 510) then
        player:setVar("ArtsAndCrafts_Prog", bit.bor(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 0)));
    end
end;

