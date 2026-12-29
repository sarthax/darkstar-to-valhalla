-----------------------------------
-- Area: Southern San d'Oria
-- NPC:  Balasiel
-- Starts and Finishes: A Squire's Test, A Squire's Test II, A Knight's Test
-- Fixes: re-offer var SquiresTest_Event; Test II lvl 10 (LSB); ADVANCED_JOB_LEVEL; PLD gesture KI
-- Starts and Finishes: Methods Create Madness (Impulse Drive)
-- @zone 230
-- !pos -136 -11 64
-- Methods Create Madness events 8-13 from LSB ee1f794 Methods_Create_Madness.lua
-- (also noted in prior commented stubs in this file)
-------------------------------------
package.loaded["scripts/zones/Southern_San_dOria/TextIDs"] = nil;
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/titles");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");
require("scripts/zones/Southern_San_dOria/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    if (player:getQuestStatus(SANDORIA,METHODS_CREATE_MADNESS) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        if (wsQuest.onTrialWeaponTrade(player, trade, wsQuest.ITEM_SPEAR_OF_TRIALS, 10, 9)) then
            return;
        end
    end

    if (player:getQuestStatus(SANDORIA,A_SQUIRE_S_TEST) == QUEST_ACCEPTED) then
        if (trade:hasItemQty(940,1) and trade:getItemCount() == 1) then
            player:startEvent(0x0269);
        end
    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local methodsStatus = player:getQuestStatus(SANDORIA, METHODS_CREATE_MADNESS);
    local LvL = player:getMainLvl();
    local ASquiresTest = player:getQuestStatus(SANDORIA, A_SQUIRE_S_TEST);
    local ASquiresTestII = player:getQuestStatus(SANDORIA,A_SQUIRE_S_TEST_II);
    local AKnightsTest = player:getQuestStatus(SANDORIA, A_KNIGHT_S_TEST);

    if (player:getQuestStatus(SANDORIA,KNIGHT_STALKER) == QUEST_ACCEPTED and player:getVar("KnightStalker_Progress") == 2) then
        player:startEvent(63); -- DRG AF3 cutscene, doesn't appear to have a follow up.
    elseif (LvL < 7) then
        player:startEvent(0x029c);
    elseif (LvL >= 7 and ASquiresTest ~= QUEST_COMPLETED) then
        if (ASquiresTest == 0) then
            if (player:getVar("SquiresTest_Event") == 1) then
                player:startEvent(0x0277);
            else
                player:startEvent(0x0268);
            end
        elseif (ASquiresTest == QUEST_ACCEPTED) then
            player:startEvent(0x029b);
        end
    elseif (LvL >= 7 and LvL < 10) then
        player:startEvent(0x029f);
    elseif (LvL >= 10 and ASquiresTestII ~= QUEST_COMPLETED) then
        local StalactiteDew = player:hasKeyItem(STALACTITE_DEW)

        if (ASquiresTestII == QUEST_AVAILABLE) then
            player:startEvent(0x0271);
        elseif (ASquiresTestII == QUEST_ACCEPTED and StalactiteDew == false) then
            player:startEvent(0x0276);
        elseif (StalactiteDew) then
            player:startEvent(0x0272);
        else
            player:startEvent(0x029b);
        end
    elseif (LvL >= 10 and LvL < ADVANCED_JOB_LEVEL) then
        player:startEvent(0x029e);
    elseif (LvL >= ADVANCED_JOB_LEVEL and AKnightsTest ~= QUEST_COMPLETED) then
        if (AKnightsTest == 0) then
            if (player:getVar("KnightsTest_Event") == 1) then
                player:startEvent(0x027b);
            else
                player:startEvent(0x0273);
            end
        elseif (player:hasKeyItem(KNIGHTS_SOUL)) then
            player:startEvent(0x0274);
        else
            player:startEvent(0x029d);
        end
    elseif (methodsStatus == QUEST_ACCEPTED) then
        -- Methods Create Madness (Impulse Drive) -- events from LSB ee1f794
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(13); -- complete
        elseif (player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
            player:startEvent(12); -- cont 2
        else
            local hasSpear = 0;
            if (player:hasItem(wsQuest.ITEM_SPEAR_OF_TRIALS)) then
                hasSpear = 1;
            end
            player:startEvent(11, hasSpear); -- cont 1
        end
    elseif (methodsStatus == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_POL, wsQuest.ITEM_SPEAR_OF_TRIALS)) then
        player:startEvent(8); -- start
    else
        player:startEvent(0x029b);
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

    -- Methods Create Madness (LSB ee1f794 events 8-13)
    if (csid == 8) then
        wsQuest.begin(player, SANDORIA, METHODS_CREATE_MADNESS, wsQuest.ITEM_SPEAR_OF_TRIALS, option);
    elseif (csid == 11) then
        wsQuest.onContEvent(player, SANDORIA, METHODS_CREATE_MADNESS, wsQuest.ITEM_SPEAR_OF_TRIALS, option);
    elseif (csid == 9) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 13) then
        wsQuest.complete(player, SANDORIA, METHODS_CREATE_MADNESS, wsQuest.UNLOCK_IMPULSE_DRIVE, SANDORIA, 20, IMPULSE_DRIVE_LEARNED);

    elseif (csid == 0x0268) then
        if (option == 0) then
            player:addQuest(SANDORIA,A_SQUIRE_S_TEST);
        else
            player:setVar("SquiresTest_Event",1);
        end
    elseif (csid == 0x0277 and option == 0) then
        player:addQuest(SANDORIA,A_SQUIRE_S_TEST);
        player:setVar("SquiresTest_Event",0);
    elseif (csid == 0x0269) then
        if (player:getFreeSlotsCount(0) >= 1) then
            player:tradeComplete();
            player:addTitle(KNIGHT_IN_TRAINING);
            player:addItem(16565);
            player:messageSpecial(ITEM_OBTAINED, 16565); -- Spatha
            player:addFame(SANDORIA,30);
            player:completeQuest(SANDORIA,A_SQUIRE_S_TEST);
        else
           player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, 16565); -- Spatha
        end
    elseif (csid == 0x0271 or csid == 0x0276) then
        player:addQuest(SANDORIA,A_SQUIRE_S_TEST_II);
    elseif (csid == 0x0272) then
        player:tradeComplete();
        player:addTitle(SPELUNKER);
        player:delKeyItem(STALACTITE_DEW);
        player:addKeyItem(SQUIRE_CERTIFICATE);
        player:messageSpecial(KEYITEM_OBTAINED, SQUIRE_CERTIFICATE);
        player:addFame(SANDORIA,30);
        player:completeQuest(SANDORIA,A_SQUIRE_S_TEST_II);
    elseif (csid == 0x0273) then
        if (option == 0) then
            player:addQuest(SANDORIA,A_KNIGHT_S_TEST);
            player:addKeyItem(BOOK_OF_TASKS);
            player:messageSpecial(KEYITEM_OBTAINED, BOOK_OF_TASKS);
        else
            player:setVar("KnightsTest_Event",1);
        end
    elseif (csid == 0x027b and option == 0) then
        player:addQuest(SANDORIA,A_KNIGHT_S_TEST);
        player:addKeyItem(BOOK_OF_TASKS);
        player:messageSpecial(KEYITEM_OBTAINED, BOOK_OF_TASKS);
        player:setVar("KnightsTest_Event",0);
    elseif (csid == 0x0274) then
        if (player:getFreeSlotsCount(0) >= 1) then
            player:addTitle(TRIED_AND_TESTED_KNIGHT);
            player:delKeyItem(KNIGHTS_SOUL);
            player:delKeyItem(BOOK_OF_TASKS);
            player:delKeyItem(BOOK_OF_THE_WEST);
            player:delKeyItem(BOOK_OF_THE_EAST);
            player:addItem(12306);
            player:messageSpecial(ITEM_OBTAINED, 12306); -- Kite Shield
            player:unlockJob(7); --Paladin
            player:addKeyItem(JOB_GESTURE_PALADIN); -- LSB ee1f794 A_Knights_Test reward
            player:messageSpecial(KEYITEM_OBTAINED, JOB_GESTURE_PALADIN);
            player:messageSpecial(UNLOCK_PALADIN);
            player:addFame(SANDORIA,30);
            player:completeQuest(SANDORIA,A_KNIGHT_S_TEST);
        else
           player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, 12306); -- Kite Shield
        end
    elseif (csid == 63) then
        player:setVar("KnightStalker_Progress",3);
    end

end;
