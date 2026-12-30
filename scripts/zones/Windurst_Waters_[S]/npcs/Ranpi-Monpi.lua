-----------------------------------
-- Area: Windurst Waters (S)
-- NPC:  Ranpi-Monpi
-- Starts / mid / finish helper: The Dawn of Delectability (Crystal War 5)
-- !pos -115.452 -2.000 43.389 94
-- NPC id 17162717 → sql/npc_list.sql
-- Events from LSB ee1f794 The_Dawn_of_Delectability.lua
-----------------------------------
package.loaded["scripts/zones/Windurst_Waters_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Windurst_Waters_[S]/TextIDs");
require("scripts/globals/keyitems");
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
    local dawn = player:getQuestStatus(CRYSTAL_WAR, THE_DAWN_OF_DELECTABILITY);
    local prog = player:getVar("DawnDelect_Prog");

    if (dawn == QUEST_AVAILABLE) then
        player:startEvent(117);
    elseif (dawn == QUEST_ACCEPTED and prog == 4) then
        player:startEvent(118);
    elseif (dawn == QUEST_ACCEPTED and prog == 1) then
        player:startEvent(119); -- optional dialogue
    elseif (dawn == QUEST_COMPLETED or (dawn == QUEST_ACCEPTED and prog == 5)) then
        player:startEvent(120);
    elseif (dawn == QUEST_ACCEPTED) then
        player:startEvent(119);
    else
        player:startEvent(120);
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
    if (csid == 117) then
        player:addQuest(CRYSTAL_WAR, THE_DAWN_OF_DELECTABILITY);
        player:setVar("DawnDelect_Prog", 1);
    elseif (csid == 118) then
        player:delKeyItem(RANPIMONPI_SPECIALTY);
        player:addKeyItem(CULINARY_KNIFE);
        player:messageSpecial(KEYITEM_OBTAINED, CULINARY_KNIFE);
        player:setVar("DawnDelect_Prog", 5);
    end
end;
