-----------------------------------
-- Area: Western Adoulin
-- NPC: Duberasson
-- Records of Eminence: speaks of further objectives after To Kill Mocking Birds.
-- Cutscenes and values from a retail capture (2023-09-16).
-- !pos 12.348 -0.148 -114.123 256
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/quests");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    if (ENABLE_ROE ~= 1 or player:getQuestStatus(JEUNO, TO_KILL_MOCKING_BIRDS) ~= QUEST_COMPLETED) then
        return;
    end

    if (player:getVar("DuberassonAsked") == 0) then
        player:startEvent(5110, 7, 0, 3, 0);
    else
        player:startEvent(5110, 7, 23, 1757, 0);
    end
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
    if (csid == 5110) then
        player:setVar("DuberassonAsked", 1);
        if (option == 1) then
            player:startEvent(5111, 3, 16744959, -2, 911, 4045, 1999, 1985, 4);
        end
    end
end;
