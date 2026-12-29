-----------------------------------
-- Area: Port Windurst
--  NPC: Kuriodo-Moido
-- Involved In Quest: Making Amends, Wonder Wands, Orastery Woes
--  Starts and Finishes: Making Amens!
--    Working 100%
-----------------------------------
package.loaded["scripts/zones/Port_Windurst/TextIDs"] = nil;
-----------------------------------
require("scripts/globals/missions");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");
require("scripts/globals/settings");
require("scripts/globals/titles");
require("scripts/globals/keyitems");
require("scripts/zones/Port_Windurst/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(WINDURST,ORASTERY_WOES) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        if (trade:hasItemQty(wsQuest.ITEM_CLUB_OF_TRIALS,1) and trade:getItemCount() == 1) then
            local traded = trade:getItem();
            local wsPoints = 0;
            if (traded ~= nil and traded.getWeaponskillPoints ~= nil) then
                wsPoints = traded:getWeaponskillPoints();
            end
            if (wsPoints < wsQuest.WS_POINTS_REQUIRED) then
                player:startEvent(580);
            else
                player:startEvent(581, 0, 0, ANNALS_OF_TRUTH);
            end
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local orastery = player:getQuestStatus(WINDURST, ORASTERY_WOES);
    local MakingAmends = player:getQuestStatus(WINDURST,MAKING_AMENDS); --First quest in series
    local MakingAmens = player:getQuestStatus(WINDURST,MAKING_AMENS); --Second quest in series
    local WonderWands = player:getQuestStatus(WINDURST,WONDER_WANDS); --Third and final quest in series
    local pfame = player:getFameLevel(WINDURST);
    local needToZone = player:needToZone();
    local BrokenWand = player:hasKeyItem(128);

    -- Active Making Amends / Making Amens / Wonder Wands steps and chain offers first
    if (MakingAmends == QUEST_ACCEPTED) then -- MAKING AMENDS: During Quest
        player:startEvent(0x0114);
    elseif (MakingAmends == QUEST_COMPLETED and MakingAmens ~= QUEST_COMPLETED and WonderWands ~= QUEST_COMPLETED and needToZone) then -- MAKING AMENDS: After Quest
        player:startEvent(0x0117);
    elseif (MakingAmends == QUEST_COMPLETED and MakingAmens == QUEST_AVAILABLE) then
        if (pfame >=4 and not needToZone) then
            player:startEvent(0x0118); -- Start Making Amens! if prerequisites are met
        else
            player:startEvent(0x0117); -- MAKING AMENDS: After Quest
        end
    elseif (MakingAmens == QUEST_ACCEPTED and not BrokenWand) then -- Reminder for Making Amens!
        player:startEvent(0x011b);
    elseif (MakingAmens == QUEST_ACCEPTED and BrokenWand) then -- Complete Making Amens!
        player:startEvent(0x011c,GIL_RATE*6000);
    elseif (WonderWands == QUEST_ACCEPTED) then -- During Wonder Wands dialogue
        player:startEvent(0x0105);
    elseif (player:getCurrentMission(ASA) == THAT_WHICH_CURDLES_BLOOD) then
        local item = 0;
        local asaStatus = player:getVar("ASA_Status");

        -- TODO: Other Enfeebling Kits
        if (asaStatus == 0) then
            item = 2779;
        else
            printf("Error: Unknown ASA Status Encountered <%u>", asaStatus);
        end

        -- The Parameters are Item IDs for the Recipe
        player:startEvent(0x035a, item, 1134, 2778, 2778, 4099, 2778);
    -- Orastery Woes (WS) above completed-quest defaults
    elseif (orastery == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(583);
        elseif (player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
            player:startEvent(582);
        else
            local hasParam = 0;
            if (player:hasItem(wsQuest.ITEM_CLUB_OF_TRIALS)) then
                hasParam = 2;
            end
            player:startEvent(579, 0, wsQuest.ITEM_CLUB_OF_TRIALS, 0, 0, hasParam);
        end
    elseif (orastery == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_CLB, wsQuest.ITEM_CLUB_OF_TRIALS, 230)) then
        player:startEvent(578);
    elseif (WonderWands == QUEST_COMPLETED) then -- Post Wonder Wands dialogue
        player:startEvent(0x010a);
    elseif (MakingAmens == QUEST_COMPLETED) then -- Post Making Amens! dialogue (before Wonder Wands)
        player:startEvent(0x011e,0,937);
    else
        local rand = math.random(1,2);
        if (rand == 1) then
            player:startEvent(0x00e1);   -- Standard Conversation
        else
            player:startEvent(0x00e2);   -- Standard Conversation
        end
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
    if (csid == 578) then
        wsQuest.begin(player, WINDURST, ORASTERY_WOES, wsQuest.ITEM_CLUB_OF_TRIALS, option, false);
    elseif (csid == 579) then
        wsQuest.onContEvent(player, WINDURST, ORASTERY_WOES, wsQuest.ITEM_CLUB_OF_TRIALS, option, 3);
    elseif (csid == 581) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 583) then
        wsQuest.complete(player, WINDURST, ORASTERY_WOES, wsQuest.UNLOCK_BLACK_HALO, WINDURST, 20, BLACK_HALO_LEARNED);
    elseif (csid == 0x0118) then
        player:addQuest(WINDURST,MAKING_AMENS);
    elseif (csid == 0x011c) then
        player:needToZone(true);
        player:delKeyItem(BROKEN_WAND);
        player:addTitle(HAKKURURINKURUS_BENEFACTOR);
        player:addGil(GIL_RATE*6000);
        player:messageSpecial(GIL_OBTAINED,GIL_RATE*6000);
        player:addFame(WINDURST,150);
        player:completeQuest(WINDURST,MAKING_AMENS);
    end
end;



