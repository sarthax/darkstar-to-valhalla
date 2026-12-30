-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Wazyih
-- Involved: Striking a Balance (LSB ee1f794)
-- !pos -94.010 -6.000 -93.455 50
-- NPC id 16982276 → sql/npc_list.sql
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
    local status = player:getQuestStatus(AHT_URHGAN, STRIKING_A_BALANCE);
    local prog = player:getVar("StrikingBalance_Prog");
    local option = player:getVar("StrikingBalance_Option");

    if (status == QUEST_AVAILABLE) then
        if (option == 0) then
            player:startEvent(684);
        else
            player:startEvent(685);
        end
    elseif (status == QUEST_ACCEPTED and prog == 0) then
        player:startEvent(688);
    elseif (status == QUEST_ACCEPTED and prog == 1) then
        player:startEvent(689);
    elseif (status == QUEST_ACCEPTED and prog == 2) then
        player:startEvent(691);
    elseif (status == QUEST_ACCEPTED and prog == 3) then
        player:startEvent(694);
    elseif (status == QUEST_ACCEPTED and prog == 5) then
        player:startEvent(697);
    else
        player:startEvent(0x02AC);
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
    if (csid == 684) then
        player:setVar("StrikingBalance_Option", 1);
    elseif (csid == 688) then
        player:setVar("StrikingBalance_Prog", 1);
    elseif (csid == 691) then
        player:setVar("StrikingBalance_Prog", 3);
    end
end;
