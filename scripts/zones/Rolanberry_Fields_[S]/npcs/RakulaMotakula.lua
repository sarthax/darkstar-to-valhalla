-----------------------------------
-- Area: Rolanberry Fields [S]
-- NPC:  RakulaMotakula
-- Involved in: The Weekly Adventurer
-- !pos -316.786 -12.448 -118.721 91
-- Events from LSB ee1f794 The_Weekly_Adventurer.lua
-----------------------------------
package.loaded["scripts/zones/Rolanberry_Fields_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Rolanberry_Fields_[S]/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(CRYSTAL_WAR, THE_WEEKLY_ADVENTURER) ~= QUEST_ACCEPTED) then
        return;
    end

    local prog = player:getVar("WeeklyAdventurer_Prog");

    -- Quiz answers are 4-4-5 per LSB notes
    if (prog == 0) then
        player:startEvent(3);
    elseif (prog == 4) then
        player:startEvent(3, 0, 0, 0, 0, 0, 0, 0, 1); -- retry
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
    if (csid == 3) then
        if (option == 0) then
            player:setVar("WeeklyAdventurer_Prog", 1); -- passed
        elseif (option == 1) then
            player:setVar("WeeklyAdventurer_Prog", 2); -- wrong category
        elseif (option == 2) then
            player:setVar("WeeklyAdventurer_Prog", 3); -- wrong info
        end
    end
end;
