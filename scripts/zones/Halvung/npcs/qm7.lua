-----------------------------------
-- Area: Halvung
-- NPC: ??? (qm7)
-- !pos -11.610 7.935 -185.469 62
-- Involved: Saga of the Skyserpent — LILAC_RIBBON (LSB ee1f794)
-- NPC id 17031723 → sql/npc_list.sql (zone bits 62 = Halvung)
-----------------------------------
package.loaded["scripts/zones/Halvung/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Halvung/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(AHT_URHGAN, SAGA_OF_THE_SKYSERPENT) == QUEST_ACCEPTED
        and player:getVar("SagaSkyserpent_Prog") == 0
        and player:hasKeyItem(LILAC_RIBBON) == false) then
        player:addKeyItem(LILAC_RIBBON);
        player:messageSpecial(KEYITEM_OBTAINED, LILAC_RIBBON);
        player:setVar("SagaSkyserpent_Prog", 1);
    else
        player:messageSpecial(NOTHING_HAPPENS);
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
end;
