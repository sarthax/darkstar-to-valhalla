-----------------------------------
-- Area: Grauberg [S]
-- NPC:  Childerich
-- Involved in: Message on the Winds
-- !pos -312.844 16.230 -514.973 89
-- Events from LSB ee1f794 Message_on_the_Winds.lua
-----------------------------------
package.loaded["scripts/zones/Grauberg_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/globals/titles");
require("scripts/zones/Grauberg_[S]/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(CRYSTAL_WAR, MESSAGE_ON_THE_WINDS);
    local prog = player:getVar("MessageOnWinds_Prog");
    local post = player:getVar("MessageOnWinds_PostCS");

    if (status == QUEST_ACCEPTED and prog == 2) then
        player:startEvent(1);
    elseif (status == QUEST_ACCEPTED and prog == 3) then
        player:startEvent(2); -- optional
    elseif (status == QUEST_ACCEPTED and prog == 4) then
        player:startEvent(4);
    elseif (status == QUEST_ACCEPTED and prog == 5) then
        player:startEvent(5);
    elseif (status == QUEST_COMPLETED and post == 2) then
        player:startEvent(6);
    elseif (status == QUEST_COMPLETED and player:hasTitle(WINDTALKER)) then
        player:startEvent(7);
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
        player:setVar("MessageOnWinds_Prog", 3);
    elseif (csid == 4) then
        player:setVar("MessageOnWinds_Prog", 5);
    elseif (csid == 6) then
        player:setVar("MessageOnWinds_PostCS", 0);
        player:addTitle(WINDTALKER);
    end
end;
