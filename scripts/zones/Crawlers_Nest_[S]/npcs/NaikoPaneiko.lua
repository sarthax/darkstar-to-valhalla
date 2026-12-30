-----------------------------------
-- Area: Crawlers' Nest [S]
-- NPC:  NaikoPaneiko
-- Starts and Finishes: The Weekly Adventurer
-- !pos 294.030 -33.443 -28.637 171
-- Events from LSB ee1f794 The_Weekly_Adventurer.lua
-----------------------------------
package.loaded["scripts/zones/Crawlers_Nest_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Crawlers_Nest_[S]/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(CRYSTAL_WAR, THE_WEEKLY_ADVENTURER);
    local prog = player:getVar("WeeklyAdventurer_Prog");

    if (status == QUEST_AVAILABLE) then
        player:startEvent(16);
    elseif (status == QUEST_ACCEPTED) then
        if (prog == 0 or prog == 4) then
            player:startEvent(21); -- reminder / retry
        elseif (prog == 1) then
            player:startEvent(19, 171, 1, 2984, 3, 0, 10, 0, 0); -- success
        elseif (prog == 2) then
            player:setVar("WeeklyAdventurer_Prog", 4);
            player:startEvent(17);
        elseif (prog == 3) then
            player:setVar("WeeklyAdventurer_Prog", 4);
            player:startEvent(18);
        end
    else
        player:startEvent(20); -- completed default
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
    if (csid == 16) then
        npcUtil.giveKeyItem(player, SCOOPDEDICATED_LINKPEARL);
        player:addQuest(CRYSTAL_WAR, THE_WEEKLY_ADVENTURER);
    elseif (csid == 19) then
        player:delKeyItem(SCOOPDEDICATED_LINKPEARL);
        player:setVar("WeeklyAdventurer_Prog", 0);
        player:addExp(2000);
        player:addGil(2000);
        player:messageSpecial(GIL_OBTAINED, 2000);
        npcUtil.giveKeyItem(player, MAP_OF_FORT_KARUGONARUGO);
        player:completeQuest(CRYSTAL_WAR, THE_WEEKLY_ADVENTURER);
    end
end;
