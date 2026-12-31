-----------------------------------
-- Area: The_Eldieme_Necropolis_[S]
--  NPC: Heptachiond
-- Type: Quest: Requiem for the Departed
-----------------------------------
package.loaded["scripts/zones/The_Eldieme_Necropolis_[S]/TextIDs"] = nil;
require("scripts/zones/The_Eldieme_Necropolis_[S]/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/titles");

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    local quest = player:getQuestStatus(CRYSTAL_WAR, REQUIEM_FOR_THE_DEPARTED);

    if (quest == QUEST_AVAILABLE and player:hasKeyItem(BRONZE_RIBBON_OF_SERVICE) and player:getMainLvl() >= 30) then
        player:startEvent(105);
    elseif (quest == QUEST_ACCEPTED) then
        if (player:hasKeyItem(SHEAF_OF_HANDMADE_INCENSE)) then
            player:startEvent(107);
        else
            player:startEvent(106);
        end
    elseif (quest == QUEST_COMPLETED) then
        player:startEvent(108);
    else
        player:startEvent(104);
    end
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 105) then
        player:addQuest(CRYSTAL_WAR, REQUIEM_FOR_THE_DEPARTED);
    elseif (csid == 107) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, 4689);
        else
            player:addItem(4689);
            player:messageSpecial(ITEM_OBTAINED, 4689); -- Scroll of Recall-Meriph
            player:completeQuest(CRYSTAL_WAR, REQUIEM_FOR_THE_DEPARTED);
            player:delKeyItem(SHEAF_OF_HANDMADE_INCENSE);
        end
    end
end;
