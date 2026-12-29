-----------------------------------
--  Area: Aht Urhgan Whitegate
--  NPC:  Matifa
--  Type: Standard NPC
-- !pos -10.583 -1 -8.820 50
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
    if (player:getQuestStatus(AHT_URHGAN, ARTS_AND_CRAFTS) == QUEST_ACCEPTED and bit.band(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 6)) == 0) then
        player:startEvent(516);
    else
        player:startEvent(0x021d);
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
    if (csid == 516) then
        player:setVar("ArtsAndCrafts_Prog", bit.bor(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 6)));
    end
end;

