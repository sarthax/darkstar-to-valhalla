-----------------------------------
-- Area: Nashmau
-- NPC: Tsetseroon
-- Starts and Finishes: What Friends Are For
-- !pos -13 -6 69 53
-- Events from LSB ee1f794 What_Friends_Are_For.lua
-- Default dialog was already 0x0004 — kept for Prog 0.
-----------------------------------
package.loaded["scripts/zones/Nashmau/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Nashmau/TextIDs");

local CHUNK_OF_TIN_ORE = 641;
local COBALT_JELLYFISH = 4443;
local IMPERIAL_BRONZE_PIECE = 2184;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(AHT_URHGAN, WHAT_FRIENDS_ARE_FOR) == QUEST_ACCEPTED
        and player:getVar("WhatFriends_Prog") == 2
        and trade:hasItemQty(CHUNK_OF_TIN_ORE, 1)
        and trade:hasItemQty(COBALT_JELLYFISH, 1)
        and trade:getItemCount() == 2) then
        player:startEvent(18);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(AHT_URHGAN, WHAT_FRIENDS_ARE_FOR);
    local prog = player:getVar("WhatFriends_Prog");

    if (status == QUEST_AVAILABLE and prog == 0) then
        player:startEvent(4);
    elseif (status == QUEST_AVAILABLE and prog == 1) then
        player:startEvent(16);
    elseif (status == QUEST_ACCEPTED) then
        if (prog == 2) then
            player:startEvent(17);
        elseif (prog == 3) then
            player:startEvent(19);
        elseif (prog == 4) then
            player:startEvent(20);
        else
            player:startEvent(4);
        end
    elseif (status == QUEST_COMPLETED) then
        player:startEvent(21);
    else
        player:startEvent(4);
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
    if (csid == 16) then
        player:setVar("WhatFriends_Prog", 2);
        player:addQuest(AHT_URHGAN, WHAT_FRIENDS_ARE_FOR);
    elseif (csid == 18) then
        player:confirmTrade();
        npcUtil.giveKeyItem(player, POT_OF_TSETSEROONS_STEW);
        player:setVar("WhatFriends_Prog", 3);
    elseif (csid == 20) then
        if (player:hasKeyItem(MAP_OF_AYDEEWA_SUBTERRANE)) then
            if (npcUtil.giveItem(player, IMPERIAL_BRONZE_PIECE)) then
                player:completeQuest(AHT_URHGAN, WHAT_FRIENDS_ARE_FOR);
                player:setVar("WhatFriends_Prog", 0);
            end
        else
            player:completeQuest(AHT_URHGAN, WHAT_FRIENDS_ARE_FOR);
            player:setVar("WhatFriends_Prog", 0);
            npcUtil.giveKeyItem(player, MAP_OF_AYDEEWA_SUBTERRANE);
        end
    end
end;
