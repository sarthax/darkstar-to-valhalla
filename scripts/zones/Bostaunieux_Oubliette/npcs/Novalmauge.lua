-----------------------------------
-- Area: Bostaunieux Obliette
-- NPC:  Novalmauge
-- Starts and Finishes Quest: The Rumor, Souls in Shadow
-- Involved in Quest: The Holy Crest, Trouble at the Sluice
-- !pos 70 -24 21 167
-----------------------------------
package.loaded["scripts/zones/Bostaunieux_Oubliette/TextIDs"] = nil;
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/titles");
require("scripts/globals/keyitems");
require("scripts/globals/shop");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");
require("scripts/zones/Bostaunieux_Oubliette/TextIDs");
require("scripts/globals/pathfind");

local path = {
41.169430, -24.000000, 19.860674,
42.256676, -24.000000, 19.885197,
41.168694, -24.000000, 19.904638,
21.859211, -24.010996, 19.792259,
51.917370, -23.924366, 19.970068,
74.570229, -24.024828, 20.103880,
44.533886, -23.947662, 19.926519
};

function onSpawn(npc)
    npc:initNpcAi();
    npc:setPos(pathfind.first(path));
    onPath(npc);
end;

function onPath(npc)
    pathfind.patrol(npc, path);
end;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    -- Souls in Shadow (LSB ee1f794 events 0-5)
    if (player:getQuestStatus(SANDORIA,SOULS_IN_SHADOW) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        if (wsQuest.onTrialWeaponTrade(player, trade, wsQuest.ITEM_SCYTHE_OF_TRIALS, 2, 1)) then
            npc:wait(-1);
            return;
        end
    end

    if (player:getVar("troubleAtTheSluiceVar") == 2) then
        if (trade:hasItemQty(959,1) and trade:getItemCount() == 1) then -- Trade Dahlia
            player:startEvent(0x0011);
            npc:wait(-1);
        end
    end
    if (player:getQuestStatus(SANDORIA,THE_RUMOR) == QUEST_ACCEPTED) then
        local count = trade:getItemCount();
        local BeastBlood = trade:hasItemQty(930,1)
        if (BeastBlood == true and count == 1) then
            player:startEvent(0x000c);
            npc:wait(-1);
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local souls = player:getQuestStatus(SANDORIA, SOULS_IN_SHADOW);
    npc:wait(-1);

    if (souls == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(5);
        elseif (player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
            player:startEvent(4);
        else
            local hasItem = 0;
            if (player:hasItem(wsQuest.ITEM_SCYTHE_OF_TRIALS)) then
                hasItem = 1;
            end
            player:startEvent(3, hasItem);
        end
        return;
    elseif (souls == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_SYH, wsQuest.ITEM_SCYTHE_OF_TRIALS)) then
        player:startEvent(0);
        return;
    end

    local troubleAtTheSluice = player:getQuestStatus(SANDORIA,TROUBLE_AT_THE_SLUICE);
    local TheHolyCrest = player:getVar("TheHolyCrest_Event");
    local tatsVar = player:getVar("troubleAtTheSluiceVar");
    local theRumor = player:getQuestStatus(SANDORIA,THE_RUMOR);
    local crestCheck = player:getVar("theHolyCrestCheck");

    -- The Holy Crest Quest
    if (TheHolyCrest == 1) then
        player:startEvent(0x0006);
    elseif (TheHolyCrest == 2 and crestCheck == 0) then
        player:startEvent(0x0007);
        player:setVar("theHolyCrestCheck",1);
    -- Trouble at the Sluice Quest
    elseif (tatsVar == 1) then
        player:startEvent(0x000f);
        player:setVar("troubleAtTheSluiceVar",2);
    elseif (tatsVar == 2) then
        player:startEvent(0x0010);
    -- The rumor Quest
    elseif (theRumor == QUEST_AVAILABLE and player:getFameLevel(SANDORIA) >= 3 and player:getMainLvl() >= 10) then
        player:startEvent(0x000d);
    elseif (theRumor == QUEST_ACCEPTED) then
        player:startEvent(0x000b);
    elseif (theRumor == QUEST_COMPLETED) then
        player:startEvent(0x000e); -- Standard dialog after "The Rumor"
        player:setVar("theHolyCrestCheck",0);
    else
        player:startEvent(0x000a); -- Standard dialog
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

function onEventFinish(player,csid,option,npc)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);

    if (csid == 0) then
        wsQuest.begin(player, SANDORIA, SOULS_IN_SHADOW, wsQuest.ITEM_SCYTHE_OF_TRIALS, option);
    elseif (csid == 3) then
        wsQuest.onContEvent(player, SANDORIA, SOULS_IN_SHADOW, wsQuest.ITEM_SCYTHE_OF_TRIALS, option);
    elseif (csid == 1) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 5) then
        -- TODO(ID needs Claude lookup): SPIRAL_HELL_LEARNED TextID
        wsQuest.complete(player, SANDORIA, SOULS_IN_SHADOW, wsQuest.UNLOCK_SPIRAL_HELL, SANDORIA, 20, nil);
    elseif (csid == 0x0006) then
        player:setVar("TheHolyCrest_Event",2);
    elseif (csid == 0x0011) then
        player:tradeComplete();
        player:addKeyItem(NEUTRALIZER);
        player:messageSpecial(KEYITEM_OBTAINED,NEUTRALIZER);
        player:setVar("troubleAtTheSluiceVar",0);
        player:setVar("theHolyCrestCheck",0);
    elseif (csid == 0x000d and option == 1) then
        player:addQuest(SANDORIA,THE_RUMOR);
    elseif (csid == 0x000c) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,4853); -- Scroll of Drain
        else
            player:tradeComplete();
            player:addItem(4853);
            player:messageSpecial(ITEM_OBTAINED, 4853); -- Scroll of Drain

            player:addFame(SANDORIA,30);
            player:completeQuest(SANDORIA,THE_RUMOR);
        end
    end

    npc:wait(0);
end;