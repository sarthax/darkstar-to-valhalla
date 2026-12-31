-----------------------------------
-- Area: Windurst_Waters_[S]
--  NPC: Hampu-Kampu
-- Type: Quest: Say It with a Handbag
-----------------------------------
package.loaded["scripts/zones/Windurst_Waters_[S]/TextIDs"] = nil;
require("scripts/zones/Windurst_Waters_[S]/TextIDs");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/titles");

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    local quest = player:getQuestStatus(CRYSTAL_WAR, SAY_IT_WITH_A_HANDBAG);
    local cs = player:getVar("sayItWithAHandbagCS");

    if (quest == QUEST_COMPLETED) then
        player:startEvent(175);
    elseif (player:hasKeyItem(REPAIRED_HANDBAG) and cs == 4) then
        player:startEvent(174);
    elseif (player:hasKeyItem(TORN_PATCHES_OF_LEATHER) or cs == 3) then
        player:startEvent(173);
    elseif (quest == QUEST_ACCEPTED and cs == 1) then
        player:startEvent(172);
    elseif (quest == QUEST_ACCEPTED) then
        player:startEvent(170);
    else
        player:startEvent(169);
    end
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 169) then
        player:addQuest(CRYSTAL_WAR, SAY_IT_WITH_A_HANDBAG);
    elseif (csid == 172) then
        player:addKeyItem(TORN_PATCHES_OF_LEATHER);
        player:messageSpecial(KEYITEM_OBTAINED, TORN_PATCHES_OF_LEATHER);
    elseif (csid == 174) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, 19110);
        else
            player:addItem(19110);
            player:messageSpecial(ITEM_OBTAINED, 19110); -- Trainee's Needle
            player:completeQuest(CRYSTAL_WAR, SAY_IT_WITH_A_HANDBAG);
            player:delKeyItem(REPAIRED_HANDBAG);
            player:setVar("sayItWithAHandbagCS", 0);
            player:setVar("sayItWithAHandbagBonusCS", 1);
        end
    end
end;
