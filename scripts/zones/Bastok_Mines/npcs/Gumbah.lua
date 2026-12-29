-----------------------------------
-- Area: Bastok Mines
-- NPC: Gumbah
-- Finishes Quest: Blade of Darkness
-- Starts and Finishes: Inheritance (Ground Strike)
-- WS events 190-194 from LSB ee1f794 Inheritance.lua
-----------------------------------
package.loaded["scripts/zones/Bastok_Mines/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");
require("scripts/zones/Bastok_Mines/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(BASTOK,INHERITANCE) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        wsQuest.onTrialWeaponTrade(player, trade, wsQuest.ITEM_SWORD_OF_TRIALS, 192, 193);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local inheritance = player:getQuestStatus(BASTOK, INHERITANCE);
    if (inheritance == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(194);
        else
            local hide = 0;
            if (player:hasItem(wsQuest.ITEM_SWORD_OF_TRIALS) or player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
                hide = 1;
            end
            player:startEvent(191, hide);
        end
        return;
    elseif (inheritance == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_GSD, wsQuest.ITEM_SWORD_OF_TRIALS)) then
        player:startEvent(190);
        return;
    end

    local bladeDarkness = player:getQuestStatus(BASTOK, BLADE_OF_DARKNESS);

    if (player:getMainLvl() >= ADVANCED_JOB_LEVEL and  bladeDarkness == QUEST_AVAILABLE) then
        --DARK KNIGHT QUEST
        player:startEvent(0x0063);
    elseif (bladeDarkness == QUEST_COMPLETED and player:getQuestStatus(BASTOK,BLADE_OF_DEATH) == QUEST_AVAILABLE) then
        player:startEvent(0x0082);
    elseif ((player:hasCompletedMission(BASTOK, ON_MY_WAY) == true)
    or ((player:getCurrentMission(BASTOK) == ON_MY_WAY) and (player:getVar("MissionStatus") == 3)))
        and (player:getVar("[B7-2]Werei") == 0) then
        player:startEvent(0x00b1);
    else
        --DEFAULT
        player:startEvent(0x0034);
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

    if (csid == 190) then
        wsQuest.begin(player, BASTOK, INHERITANCE, wsQuest.ITEM_SWORD_OF_TRIALS, option, false);
    elseif (csid == 191) then
        wsQuest.onContEvent(player, BASTOK, INHERITANCE, wsQuest.ITEM_SWORD_OF_TRIALS, option);
    elseif (csid == 193) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 194) then
        -- TODO(ID needs Claude lookup): GROUND_STRIKE_LEARNED TextID
        wsQuest.complete(player, BASTOK, INHERITANCE, wsQuest.UNLOCK_GROUND_STRIKE, BASTOK, 20, nil);
    elseif (csid == 0x0063) then
        player:addQuest(BASTOK, BLADE_OF_DARKNESS);
    elseif (csid == 0x0082) then
        player:addQuest(BASTOK, BLADE_OF_DEATH);
        player:addKeyItem(LETTER_FROM_ZEID);
        player:messageSpecial(KEYITEM_OBTAINED,LETTER_FROM_ZEID);
    elseif (csid == 0x00b1) then
        player:setVar("[B7-2]Werei", 1);
    end
end;
