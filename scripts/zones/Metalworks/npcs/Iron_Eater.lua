-----------------------------------
-- Area: Metalworks
-- NPC:  Iron Eater
-- Involved in Missions
-- Starts and Finishes: The Weight of Your Limits (Steel Cyclone)
-- !pos 92.936 -19.532 1.814 237
-- WS events 790-794 from LSB ee1f794 The_Weight_of_Your_Limits.lua
-----------------------------------
package.loaded["scripts/zones/Metalworks/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/missions");
require("scripts/zones/Metalworks/TextIDs");
require("scripts/globals/titles");
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(BASTOK,THE_WEIGHT_OF_YOUR_LIMITS) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        wsQuest.onTrialWeaponTrade(player, trade, wsQuest.ITEM_AXE_OF_TRIALS, 792, 793);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local weightStatus = player:getQuestStatus(BASTOK, THE_WEIGHT_OF_YOUR_LIMITS);
    if (weightStatus == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(794);
        else
            local hide = 0;
            if (player:hasItem(wsQuest.ITEM_AXE_OF_TRIALS) or player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
                hide = 1;
            end
            player:startEvent(791, hide);
        end
        return;
    elseif (weightStatus == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_GAX, wsQuest.ITEM_AXE_OF_TRIALS)) then
        player:startEvent(790);
        return;
    end

    local currentMission = player:getCurrentMission(BASTOK);
    local missionStatus = player:getVar("MissionStatus");

    if (currentMission == THE_FOUR_MUSKETEERS and missionStatus == 0) then -- Four Musketeers
        player:startEvent(0x02cb);
    elseif (currentMission == WHERE_TWO_PATHS_CONVERGE and player:getVar("BASTOK92") == 0) then
        player:startEvent(0x030c);
    elseif (currentMission == WHERE_TWO_PATHS_CONVERGE and player:getVar("BASTOK92") == 2) then
        player:startEvent(0x030e);
    elseif (player:getVar("Flagbastok") == 1) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,182);
        else
            player:setVar("Flagbastok",0);
            player:addItem(182);
            player:messageSpecial(ITEM_OBTAINED,182);
        end
    elseif (currentMission == THE_FOUR_MUSKETEERS and missionStatus == 1) then
        player:startEvent(0x02cc);
    elseif (currentMission == THE_CHAINS_THAT_BIND_US and missionStatus == 0) then
        player:startEvent(0x02ff); -- First cutscene of mission
    elseif (currentMission == THE_CHAINS_THAT_BIND_US) and (missionStatus == 2) then
        player:showText(npc, 8596); -- Dialogue after first cutscene
    elseif (currentMission == THE_CHAINS_THAT_BIND_US) and (missionStatus == 3) then
        player:startEvent(0x0300); -- Cutscene on return from Quicksand Caves
    elseif (player:getQuestStatus(CRYSTAL_WAR,FIRES_OF_DISCONTENT) == QUEST_ACCEPTED) then
        if (player:getVar("FiresOfDiscProg") == 1) then
            player:startEvent(0x03BC);
        else
            player:startEvent(0x03BD);
        end
    else
        player:startEvent(0x025c);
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
    if (csid == 790) then
        wsQuest.begin(player, BASTOK, THE_WEIGHT_OF_YOUR_LIMITS, wsQuest.ITEM_AXE_OF_TRIALS, option, false);
    elseif (csid == 791) then
        wsQuest.onContEvent(player, BASTOK, THE_WEIGHT_OF_YOUR_LIMITS, wsQuest.ITEM_AXE_OF_TRIALS, option);
    elseif (csid == 793) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 794) then
        -- TODO(ID needs Claude lookup): STEEL_CYCLONE_LEARNED TextID
        wsQuest.complete(player, BASTOK, THE_WEIGHT_OF_YOUR_LIMITS, wsQuest.UNLOCK_STEEL_CYCLONE, BASTOK, 20, nil);
    elseif (csid == 0x02cb and option == 0) then
        player:setVar("MissionStatus",1);
    elseif (csid == 0x030c) then
        player:setVar("BASTOK92", 1);
    elseif (csid == 0x02ff and option == 0) then
        player:setVar("MissionStatus", 1);
    elseif (csid == 0x0300) then
        finishMissionTimeline(player, 1, csid, option);
    elseif (csid == 0x030e) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,182);
            player:setVar("Flagbastok",1);
        else
            player:addItem(182);
            player:messageSpecial(ITEM_OBTAINED,182);
        end
        player:setVar("BASTOK92",0);
        player:completeMission(BASTOK,WHERE_TWO_PATHS_CONVERGE);
        player:setRank(10);
        player:addGil(GIL_RATE*100000);
        player:messageSpecial(GIL_OBTAINED,GIL_RATE*100000);
        player:setTitle(296);
    elseif (csid == 0x03BC) then
        player:setVar("FiresOfDiscProg",2);
    end
end;
