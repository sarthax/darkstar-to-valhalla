-----------------------------------
-- Area: Crawlers_Nest_[S]
--  NPC: Rodeupansat
-- Type: Quest: Evil at the Inlet
-----------------------------------
package.loaded["scripts/zones/Crawlers_Nest_[S]/TextIDs"] = nil;
require("scripts/zones/Crawlers_Nest_[S]/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/titles");

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    local quest = player:getQuestStatus(CRYSTAL_WAR, EVIL_AT_THE_INLET);

    if (quest == QUEST_AVAILABLE and player:hasKeyItem(BRONZE_RIBBON_OF_SERVICE) and player:getMainLvl() >= 30) then
        player:startEvent(107);
    elseif (quest == QUEST_ACCEPTED) then
        if (player:hasKeyItem(EVIL_WARDING_SEAL)) then
            player:startEvent(108);
        else
            player:startEvent(109);
        end
    elseif (quest == QUEST_COMPLETED) then
        player:startEvent(110);
    else
        player:startEvent(106);
    end
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 107) then
        player:addQuest(CRYSTAL_WAR, EVIL_AT_THE_INLET);
        player:addKeyItem(EVIL_WARDING_SEAL);
        player:messageSpecial(KEYITEM_OBTAINED, EVIL_WARDING_SEAL);
    elseif (csid == 109) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, 4687);
        else
            player:addItem(4687);
            player:messageSpecial(ITEM_OBTAINED, 4687); -- Scroll of Recall-Jugner
            player:completeQuest(CRYSTAL_WAR, EVIL_AT_THE_INLET);
        end
    end
end;
