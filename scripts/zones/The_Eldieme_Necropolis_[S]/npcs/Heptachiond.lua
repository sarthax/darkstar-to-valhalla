-----------------------------------
-- Area: The Eldieme Necropolis [S]
-- NPC:  Heptachiond
-- Starts and Finishes Quest: Requiem for the Departed
-- Ported from LSB ee1f794
-- !pos 256 -32 20 175
-----------------------------------
package.loaded["scripts/zones/The_Eldieme_Necropolis_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/zones/The_Eldieme_Necropolis_[S]/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");
require("scripts/globals/npc_util");

local SCROLL_OF_RECALL_MERIPH = 4689; -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- REQUIEM_FOR_THE_DEPARTED = 23
    -- BRONZE_RIBBON_OF_SERVICE = 924
    -- SHEAF_OF_HANDMADE_INCENSE = 970
    local rftd = player:getQuestStatus(CRYSTAL_WAR, REQUIEM_FOR_THE_DEPARTED);

    -- LSB TODO: Change to BRASS_RIBBON_OF_SERVICE when Campaign is added.
    if (rftd == QUEST_AVAILABLE and player:hasKeyItem(BRONZE_RIBBON_OF_SERVICE) and player:getMainLvl() >= 30) then
        player:startEvent(105); -- Start quest
    elseif (rftd == QUEST_ACCEPTED) then
        if (player:hasKeyItem(SHEAF_OF_HANDMADE_INCENSE)) then
            player:startEvent(107); -- During quest (with incense KI)
        else
            player:startEvent(106); -- During quest (before incense KI)
        end
    elseif (rftd == QUEST_COMPLETED) then
        player:startEvent(108); -- After quest
    else
        player:startEvent(104); -- Standard dialog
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
    if (csid == 105) then
        player:addQuest(CRYSTAL_WAR, REQUIEM_FOR_THE_DEPARTED);
    elseif (csid == 107) then
        if (npcUtil.giveItem(player, SCROLL_OF_RECALL_MERIPH)) then
            player:delKeyItem(SHEAF_OF_HANDMADE_INCENSE);
            player:completeQuest(CRYSTAL_WAR, REQUIEM_FOR_THE_DEPARTED);
        end
    end
end;
