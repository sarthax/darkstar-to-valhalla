-----------------------------------
-- Area: Crawlers' Nest [S]
-- NPC:  Rodeupansat
-- Starts and Finishes Quest: Evil at the Inlet
-- Ported from LSB ee1f794
-- !pos 129 -34 26 171
-----------------------------------
package.loaded["scripts/zones/Crawlers_Nest_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/Crawlers_Nest_[S]/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");
require("scripts/globals/npc_util");

local SCROLL_OF_RECALL_JUGNER = 4687; -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- EVIL_AT_THE_INLET = 21
    -- BRONZE_RIBBON_OF_SERVICE = 924
    -- EVIL_WARDING_SEAL = 968
    local evilAtTheInlet = player:getQuestStatus(CRYSTAL_WAR, EVIL_AT_THE_INLET);

    -- LSB TODO: Change to BRASS_RIBBON_OF_SERVICE when Campaign is added.
    if (evilAtTheInlet == QUEST_AVAILABLE and player:hasKeyItem(BRONZE_RIBBON_OF_SERVICE) and player:getMainLvl() >= 30) then
        player:startEvent(107); -- Start quest
    elseif (evilAtTheInlet == QUEST_ACCEPTED) then
        if (player:hasKeyItem(EVIL_WARDING_SEAL)) then
            player:startEvent(108); -- After receiving KI, before losing KI
        else
            player:startEvent(109); -- After losing KI, returning for reward
        end
    elseif (evilAtTheInlet == QUEST_COMPLETED) then
        player:startEvent(110); -- After quest
    else
        player:startEvent(106); -- Standard dialog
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
    if (csid == 107) then
        player:addQuest(CRYSTAL_WAR, EVIL_AT_THE_INLET);
        npcUtil.giveKeyItem(player, EVIL_WARDING_SEAL);
    elseif (csid == 109) then
        if (npcUtil.giveItem(player, SCROLL_OF_RECALL_JUGNER)) then
            player:completeQuest(CRYSTAL_WAR, EVIL_AT_THE_INLET);
        end
    end
end;
