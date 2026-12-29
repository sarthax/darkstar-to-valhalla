-----------------------------------
-- Area: Windurst Woods
--  NPC: Parih Vashai
-- Starts and Finishes Quest: The Fanged One, From Saplings Grow
-- !pos 117 -3 92 241
-----------------------------------
package.loaded["scripts/zones/Windurst_Woods/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Windurst_Woods/TextIDs");
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/globals/titles");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    if (player:getQuestStatus(WINDURST,FROM_SAPLINGS_GROW) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        if (trade:hasItemQty(wsQuest.ITEM_BOW_OF_TRIALS,1) and trade:getItemCount() == 1) then
            local traded = trade:getItem();
            local wsPoints = 0;
            if (traded ~= nil and traded.getWeaponskillPoints ~= nil) then
                wsPoints = traded:getWeaponskillPoints();
            end
            if (wsPoints < wsQuest.WS_POINTS_REQUIRED) then
                player:startEvent(663);
            else
                player:startEvent(664, 0, 0, ANNALS_OF_TRUTH);
            end
            return;
        end
    end

    if (trade:hasItemQty(1113,1) and trade:getItemCount() == 1) then -- Trade old earring (complete Rng AF2 quest) -- oldEarring
        local FireAndBrimstoneCS = player:getVar("fireAndBrimstone");

        if (FireAndBrimstoneCS == 5) then
            player:startEvent(0x0219, 0, 13360); -- twinstoneEarring
        end
    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local wsStatus = player:getQuestStatus(WINDURST, FROM_SAPLINGS_GROW);
    local TheFangedOne = player:getQuestStatus(WINDURST,THE_FANGED_ONE); -- RNG flag quest

    local SinHunting = player:getQuestStatus(WINDURST,SIN_HUNTING);-- RNG AF1
    local SinHuntingCS = player:getVar("sinHunting");

    local FireAndBrimstone = player:getQuestStatus(WINDURST,FIRE_AND_BRIMSTONE);-- RNG AF2
    local FireAndBrimstoneCS = player:getVar("fireAndBrimstone");

    local UnbridledPassion = player:getQuestStatus(WINDURST,UNBRIDLED_PASSION);-- RNG AF3
    local UnbridledPassionCS = player:getVar("unbridledPassion");

    local LvL = player:getMainLvl();
    local Job = player:getMainJob();

    -- COP mission
    if (player:getCurrentMission(COP) == THREE_PATHS and player:getVar("COP_Louverance_s_Path") == 1) then
            player:startEvent(0x02AE);
    -- the fanged one (active / offer only — do not swallow fallthrough)
    elseif (TheFangedOne == QUEST_AVAILABLE and player:getMainLvl() >= ADVANCED_JOB_LEVEL) then
        player:startEvent(0x015f);
    elseif (TheFangedOne == QUEST_ACCEPTED and player:hasKeyItem(OLD_TIGERS_FANG) == false) then
        player:startEvent(0x0160);
    elseif (TheFangedOne == QUEST_ACCEPTED and player:hasKeyItem(OLD_TIGERS_FANG) and player:getVar("TheFangedOne_Event") ~= 1) then
        player:startEvent(0x0165);
    elseif (TheFangedOne == QUEST_ACCEPTED and player:getVar("TheFangedOne_Event") == 1) then
        player:startEvent(0x0166);

    -- sin hunting
    elseif (SinHunting == QUEST_AVAILABLE and Job == 11 and LvL >= 40 and SinHuntingCS == 0) then
        player:startEvent(0x020b); -- start RNG AF1
    elseif (SinHuntingCS > 0 and SinHuntingCS < 5) then
        player:startEvent(0x020c); -- during quest RNG AF1
    elseif (SinHuntingCS == 5) then
        player:startEvent(0x020f); -- complete quest RNG AF1

    -- fire and brimstone
    elseif (SinHunting == QUEST_COMPLETED and Job == 11 and FireAndBrimstone == QUEST_AVAILABLE and FireAndBrimstoneCS == 0) then
        player:startEvent(0x0213); -- start RNG AF2
    elseif (FireAndBrimstoneCS > 0 and FireAndBrimstoneCS < 4) then
        player:startEvent(0x0214); -- during RNG AF2
    elseif (FireAndBrimstoneCS == 4) then
        player:startEvent(0x0217,0,13360,1113); -- second part RNG AF2
    elseif (FireAndBrimstoneCS == 5) then
        player:startEvent(0x0218,0,13360,1113); -- during second part RNG AF2

    -- Unbridled Passion
    elseif (FireAndBrimstone == QUEST_COMPLETED and Job == 11 and UnbridledPassion == QUEST_AVAILABLE and UnbridledPassionCS == 0) then
        player:startEvent(0x021d, 0, 13360); -- start RNG AF3
    elseif (UnbridledPassionCS > 0 and UnbridledPassionCS < 3) then
        player:startEvent(0x021e);-- during RNG AF3
    elseif (UnbridledPassionCS >= 3 and UnbridledPassionCS < 7) then
        player:startEvent(0x021e);-- during RNG AF3
    elseif (UnbridledPassionCS == 7) then
        player:startEvent(0x0222, 0, 14099); -- complete RNG AF3

    -- From Saplings Grow (WS) above standard dialog
    elseif (wsStatus == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(666);
        elseif (player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
            player:startEvent(665);
        else
            local hasParam = 0;
            if (player:hasItem(wsQuest.ITEM_BOW_OF_TRIALS)) then
                hasParam = 2;
            end
            player:startEvent(662, 0, wsQuest.ITEM_BOW_OF_TRIALS, 0, 0, hasParam);
        end
    elseif (wsStatus == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_ARC, wsQuest.ITEM_BOW_OF_TRIALS, 250)) then
        player:startEvent(661);
    -- standard dialog
    else
        player:startEvent(0x0152);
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

    if (csid == 661) then
        wsQuest.begin(player, WINDURST, FROM_SAPLINGS_GROW, wsQuest.ITEM_BOW_OF_TRIALS, option, false);
    elseif (csid == 662) then
        wsQuest.onContEvent(player, WINDURST, FROM_SAPLINGS_GROW, wsQuest.ITEM_BOW_OF_TRIALS, option, 3);
    elseif (csid == 664) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 666) then
        wsQuest.complete(player, WINDURST, FROM_SAPLINGS_GROW, wsQuest.UNLOCK_EMPYREAL_ARROW, WINDURST, 20, EMPYREAL_ARROW_LEARNED);
    elseif (csid == 0x015f) then
        player:addQuest(WINDURST,THE_FANGED_ONE);
        player:setVar("TheFangedOneCS", 1);
    elseif (csid == 0x0165 or csid == 0x0166) then
        if (player:getFreeSlotsCount(0) >= 1 and player:hasItem(13117) == false) then
            player:delKeyItem(OLD_TIGERS_FANG);
            player:setVar("TheFangedOne_Event",0);
            player:setVar("TheFangedOneCS",0);
            player:addTitle(THE_FANGED_ONE);
            player:addItem(13117);
            player:messageSpecial(ITEM_OBTAINED,13117);
            player:unlockJob(11);
            player:messageSpecial(PERIH_VASHAI_DIALOG);
            player:addFame(WINDURST, 30);
            player:completeQuest(WINDURST,THE_FANGED_ONE);
        else
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,13117);
            player:setVar("TheFangedOne_Event",1);
        end
    elseif (csid == 0x020b) then -- start quest RNG AF1
        player:addQuest(WINDURST,SIN_HUNTING);
        player:addKeyItem(CHIEFTAINNESS_TWINSTONE_EARRING);
        player:messageSpecial(KEYITEM_OBTAINED,CHIEFTAINNESS_TWINSTONE_EARRING);
        player:setVar("sinHunting",1);
    elseif (csid == 0x020f) then -- complete quest RNG AF1
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,17188);
        else
            player:addItem(17188);
            player:messageSpecial(ITEM_OBTAINED,17188);
            player:completeQuest(WINDURST,SIN_HUNTING);
            player:delKeyItem(CHIEFTAINNESS_TWINSTONE_EARRING);
            player:delKeyItem(PERCHONDS_ENVELOPE);
            player:setVar("sinHunting",0);
        end
    elseif (csid == 0x0213) then -- start RNG AF2
        player:addQuest(WINDURST,FIRE_AND_BRIMSTONE);
        player:setVar("fireAndBrimstone",1);
    elseif (csid == 0x0217) then -- start second part RNG AF2
        player:setVar("fireAndBrimstone",5);
    elseif (csid == 0x0219) then -- complete quest RNG AF2
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,12518);
        else
            player:tradeComplete();
            player:addItem(12518);
            player:messageSpecial(ITEM_OBTAINED,12518);
            player:completeQuest(WINDURST,FIRE_AND_BRIMSTONE);
            player:setVar("fireAndBrimstone",0);
        end
    elseif (csid == 0x021d) then -- start RNG AF3
        player:addQuest(WINDURST,UNBRIDLED_PASSION);
        player:setVar("unbridledPassion",1);
    elseif (csid == 0x0222) then -- complete quest RNG AF3
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,14099);
        else
            player:addItem(14099);
            player:messageSpecial(ITEM_OBTAINED,14099);
            player:completeQuest(WINDURST,UNBRIDLED_PASSION);
            player:delKeyItem(KOHS_LETTER);
            player:setVar("unbridledPassion",0);
        end
    elseif (csid == 0x02AE) then
        player:setVar("COP_Louverance_s_Path",2);
    end

end;
