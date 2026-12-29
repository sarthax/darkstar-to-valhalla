-----------------------------------
-- Area: Port Bastok
-- NPC:  Oggbi
-- Starts and Finishes: Ghosts of the Past, The First Meeting
-- Starts and Finishes: The Walls of Your Mind (Asuran Fists)
-- @zone 236
-- !pos -159 -7 5
-- WS events 286-290 from LSB ee1f794 The_Walls_of_Your_Mind.lua
-----------------------------------
package.loaded["scripts/zones/Port_Bastok/TextIDs"] = nil;
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");
require("scripts/zones/Port_Bastok/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    if (player:getQuestStatus(BASTOK,THE_WALLS_OF_YOUR_MIND) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        if (wsQuest.onTrialWeaponTrade(player, trade, wsQuest.ITEM_KNUCKLES_OF_TRIALS, 288, 289)) then
            return;
        end
    end

    if (player:getQuestStatus(BASTOK,GHOSTS_OF_THE_PAST) == QUEST_ACCEPTED) then
        if (trade:hasItemQty(13122,1) and trade:getItemCount() == 1) then -- Trade Miner's Pendant
            player:startEvent(0x00e8); -- Finish Quest "Ghosts of the Past"
        end
    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local walls = player:getQuestStatus(BASTOK, THE_WALLS_OF_YOUR_MIND);
    if (walls == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(290);
        else
            local hide = 0;
            if (player:hasItem(wsQuest.ITEM_KNUCKLES_OF_TRIALS) or player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
                hide = 1;
            end
            player:startEvent(287, hide);
        end
        return;
    elseif (walls == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_H2H, wsQuest.ITEM_KNUCKLES_OF_TRIALS)) then
        player:startEvent(286);
        return;
    end

    ghostsOfThePast = player:getQuestStatus(BASTOK,GHOSTS_OF_THE_PAST);
    theFirstMeeting = player:getQuestStatus(BASTOK,THE_FIRST_MEETING);
    mLvl = player:getMainLvl();
    mJob = player:getMainJob();

    if (ghostsOfThePast == QUEST_AVAILABLE and mJob == 2 and mLvl >= 40) then
        player:startEvent(0x00e7); -- Start Quest "Ghosts of the Past"
    elseif (ghostsOfThePast == QUEST_COMPLETED and player:needToZone() == false and theFirstMeeting == QUEST_AVAILABLE and mJob == 2 and mLvl >= 50) then
        player:startEvent(0x00e9); -- Start Quest "The First Meeting"
    elseif (player:hasKeyItem(LETTER_FROM_DALZAKK) and player:hasKeyItem(SANDORIAN_MARTIAL_ARTS_SCROLL)) then
        player:startEvent(0x00ea); -- Finish Quest "The First Meeting"
    else
        player:startEvent(0x00e6); -- Standard Dialog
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

    if (csid == 286) then
        wsQuest.begin(player, BASTOK, THE_WALLS_OF_YOUR_MIND, wsQuest.ITEM_KNUCKLES_OF_TRIALS, option, false);
    elseif (csid == 287) then
        wsQuest.onContEvent(player, BASTOK, THE_WALLS_OF_YOUR_MIND, wsQuest.ITEM_KNUCKLES_OF_TRIALS, option);
    elseif (csid == 289) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 290) then
        -- TODO(ID needs Claude lookup): ASURAN_FISTS_LEARNED TextID
        wsQuest.complete(player, BASTOK, THE_WALLS_OF_YOUR_MIND, wsQuest.UNLOCK_ASURAN_FISTS, BASTOK, 20, nil);
    elseif (csid == 0x00e7) then
        player:addQuest(BASTOK,GHOSTS_OF_THE_PAST);
    elseif (csid == 0x00e8) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,17478); -- Beat Cesti
        else
            player:tradeComplete();
            player:addItem(17478);
            player:messageSpecial(ITEM_OBTAINED,17478); -- Beat Cesti
            player:needToZone(true);
            player:addFame(BASTOK,AF1_FAME);
            player:completeQuest(BASTOK,GHOSTS_OF_THE_PAST);
        end
    elseif (csid == 0x00e9) then
        player:addQuest(BASTOK,THE_FIRST_MEETING);
    elseif (csid == 0x00ea) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,14090); -- Temple Gaiters
        else
            player:delKeyItem(LETTER_FROM_DALZAKK);
            player:delKeyItem(SANDORIAN_MARTIAL_ARTS_SCROLL);
            player:addItem(14090);
            player:messageSpecial(ITEM_OBTAINED,14090); -- Temple Gaiters
            player:addFame(BASTOK,AF2_FAME);
            player:completeQuest(BASTOK,THE_FIRST_MEETING);
        end
    end

end;
