-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC:  Ahaadah
-- !pos -70.243 -5.999 105.246 50
-- Involved: The Prankster (LSB ee1f794)
-- NPC id 16982261 → sql/npc_list.sql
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
    local status = player:getQuestStatus(AHT_URHGAN, THE_PRANKSTER);
    local prog = player:getVar("Prankster_Prog");

    if (status == QUEST_AVAILABLE) then
        player:startEvent(1);
    elseif (status == QUEST_ACCEPTED and prog == 0) then
        player:startEvent(15);
    elseif (status == QUEST_ACCEPTED and prog == 1) then
        player:startEvent(16);
    elseif (status == QUEST_ACCEPTED) then
        player:startEvent(17);
    elseif (status == QUEST_COMPLETED) then
        player:startEvent(18);
    else
        player:startEvent(0x0366); -- default (LSB DefaultActions 870)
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
    if (csid == 1) then
        player:addQuest(AHT_URHGAN, THE_PRANKSTER);
    end
end;
