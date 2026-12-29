-----------------------------------
-- Area: Kazham
-- NPC:  Jakoh Wahcondalo
-- !pos 101 -16 -115 250
-- Starts and Finishes: Cloak and Dagger (Evisceration)
-- WS events 279-284 from LSB ee1f794 Cloak_and_Dagger.lua
-----------------------------------
package.loaded["scripts/zones/Kazham/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/missions");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");
require("scripts/zones/Kazham/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(OUTLANDS,CLOAK_AND_DAGGER) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        wsQuest.onTrialWeaponTrade(player, trade, wsQuest.ITEM_DAGGER_OF_TRIALS, 281, 282);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local cloakStatus = player:getQuestStatus(OUTLANDS, CLOAK_AND_DAGGER);

    -- Cloak and Dagger (Evisceration) -- events from LSB ee1f794
    if (cloakStatus == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(284); -- complete
        elseif (player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
            player:startEvent(283); -- cont 2
        else
            local hasDagger = 0;
            if (player:hasItem(wsQuest.ITEM_DAGGER_OF_TRIALS)) then
                hasDagger = 2;
            end
            player:startEvent(280, 0, wsQuest.ITEM_DAGGER_OF_TRIALS, 0, 0, hasDagger); -- cont 1
        end
        return;
    elseif (cloakStatus == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_DAG, wsQuest.ITEM_DAGGER_OF_TRIALS, 230)) then
        player:startEvent(279); -- start
        return;
    end

    if (player:getCurrentMission(ZILART) == KAZAMS_CHIEFTAINESS) then
        player:startEvent(0x0072);
    elseif (player:getCurrentMission(ZILART) == THE_TEMPLE_OF_UGGALEPIH) then
        player:startEvent(0x0073);
    elseif (player:getCurrentMission(WINDURST) == AWAKENING_OF_THE_GODS and player:getVar("MissionStatus") == 2) then
        player:startEvent(0x0109);
    else
        player:startEvent(0x0071);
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

    if (csid == 279) then
        -- LSB Cloak_and_Dagger: begin without option check
        wsQuest.begin(player, OUTLANDS, CLOAK_AND_DAGGER, wsQuest.ITEM_DAGGER_OF_TRIALS, option, false);
    elseif (csid == 280) then
        -- abandon option 3 (LSB); reissue option 1
        wsQuest.onContEvent(player, OUTLANDS, CLOAK_AND_DAGGER, wsQuest.ITEM_DAGGER_OF_TRIALS, option, 3);
    elseif (csid == 282) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 284) then
        wsQuest.complete(player, OUTLANDS, CLOAK_AND_DAGGER, wsQuest.UNLOCK_EVISCERATION, WINDURST, 20, EVISCERATION_LEARNED);
    elseif (csid == 0x0072) then
        player:addKeyItem(SACRIFICIAL_CHAMBER_KEY);
        player:messageSpecial(KEYITEM_OBTAINED,SACRIFICIAL_CHAMBER_KEY);
        player:completeMission(ZILART,KAZAMS_CHIEFTAINESS);
        player:addMission(ZILART,THE_TEMPLE_OF_UGGALEPIH);
    elseif (csid == 0x0109) then
        player:setVar("MissionStatus",3);
    end

end;
