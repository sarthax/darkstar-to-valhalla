-----------------------------------
-- Area: Garlaige Citadel [S]
-- NPC:  Rarcasmeault
-- Starts and Finishes: The Flipside of Things
-- !pos 146.175 -6.000 93.040 164
-- Events from LSB ee1f794 The_Flipside_of_Things.lua
-----------------------------------
package.loaded["scripts/zones/Garlaige_Citadel_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Garlaige_Citadel_[S]/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(CRYSTAL_WAR, THE_FLIPSIDE_OF_THINGS);

    if (status == QUEST_AVAILABLE) then
        player:startEvent(6);
    elseif (status == QUEST_ACCEPTED) then
        if (player:hasKeyItem(FIREPOWER_CASE)) then
            player:startEvent(9); -- complete
        else
            player:startEvent(8); -- reminder
        end
    else
        player:startEvent(4); -- completed default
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
    if (csid == 6 and option == 1) then
        player:addQuest(CRYSTAL_WAR, THE_FLIPSIDE_OF_THINGS);
    elseif (csid == 9) then
        player:delKeyItem(FIREPOWER_CASE);
        player:addExp(2000);
        player:addGil(2000);
        player:messageSpecial(GIL_OBTAINED, 2000);
        npcUtil.giveKeyItem(player, MAP_OF_VUNKERL_INLET);
        player:completeQuest(CRYSTAL_WAR, THE_FLIPSIDE_OF_THINGS);
    end
end;
