-----------------------------------
-- Area: Nashmau
-- NPC: Tataroon
-- Involved: Led Astray (LSB ee1f794)
-----------------------------------
package.loaded["scripts/zones/Nashmau/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Nashmau/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");

local IMPERIAL_SILVER_PIECE = 2185; -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(AHT_URHGAN, LED_ASTRAY) == QUEST_ACCEPTED
        and player:getVar("LedAstray_Prog") == 4
        and player:hasKeyItem(LETTER_FROM_BERNAHN)) then
        player:startEvent(305);
    else
        player:startEvent(0x010E); -- 270 default (LSB DefaultActions)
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
    if (csid == 305) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, IMPERIAL_SILVER_PIECE);
        else
            player:addItem(IMPERIAL_SILVER_PIECE);
            player:messageSpecial(ITEM_OBTAINED, IMPERIAL_SILVER_PIECE);
            player:delKeyItem(LETTER_FROM_BERNAHN);
            player:setVar("LedAstray_Prog", 0);
            player:setVar("LedAstray_Stage", 0);
            player:completeQuest(AHT_URHGAN, LED_ASTRAY);
        end
    end
end;
