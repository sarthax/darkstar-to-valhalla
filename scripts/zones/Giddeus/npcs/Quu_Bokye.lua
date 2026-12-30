-----------------------------------
-- Area: Giddeus
-- NPC:  Quu Bokye
-- Involved in Quest: Dark Legacy; Early Bird; The Lost Book (LSB ee1f794)
-- !pos -159 16 181 145
-----------------------------------
package.loaded["scripts/zones/Giddeus/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Giddeus/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/keyitems");

local MYTHRIL_BEASTCOIN = 749; -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    if (player:getVar("darkLegacyCS") == 3 and trade:hasItemQty(4445,1) and trade:getItemCount() == 1) then -- Trade Yagudo Cherries
        player:startEvent(0x003e);

    elseif (player:getVar("EARLY_BIRD_TRACK_BOOK") == 1 and trade:hasItemQty(750,1) and trade:getItemCount() == 1) then
        player:startEvent(0x003a);

    -- The Lost Book (LSB event 65): Mythril Beastcoin → LEATHERBOUND_BOOK
    elseif (player:getQuestStatus(CRYSTAL_WAR, THE_LOST_BOOK) == QUEST_ACCEPTED
        and player:getVar("LostBook_Prog") == 1
        and trade:hasItemQty(MYTHRIL_BEASTCOIN, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(65);

    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    if (player:getVar("darkLegacyCS") == 3) then
        player:startEvent(0x003d);

    elseif (player:getVar("EARLY_BIRD_TRACK_BOOK") == 1) then
        player:startEvent(0x0039);

    elseif (player:getVar("EARLY_BIRD_TRACK_BOOK") == 2) then
        player:startEvent(0x003b);

    -- The Lost Book reminder (LSB event 64) while waiting for trade
    elseif (player:getQuestStatus(CRYSTAL_WAR, THE_LOST_BOOK) == QUEST_ACCEPTED
        and player:getVar("LostBook_Prog") == 1
        and player:hasKeyItem(LEATHERBOUND_BOOK) == false) then
        player:startEvent(64);

    else
        player:startEvent(0x0038);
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

    if (csid == 0x003e) then
        player:tradeComplete();
        player:setVar("darkLegacyCS",4);

    elseif (csid == 0x003a) then
        player:tradeComplete();
        player:setVar("EARLY_BIRD_TRACK_BOOK",2);
        player:addKeyItem(ART_FOR_EVERYONE);
        player:messageSpecial(KEYITEM_OBTAINED,ART_FOR_EVERYONE);

    elseif (csid == 65) then
        player:tradeComplete();
        player:addKeyItem(LEATHERBOUND_BOOK);
        player:messageSpecial(KEYITEM_OBTAINED, LEATHERBOUND_BOOK);
        player:setVar("LostBook_Prog", 2);
    end

end;
