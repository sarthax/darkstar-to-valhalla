-----------------------------------
--  Area: Aht Urhgan Whitegate
--  NPC:  Ekhu Pesshyadha
--  Type: Standard NPC
-- !pos -13.043 0.999 103.423 50
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/quests");
require("scripts/globals/keyitems");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local gotItAllProg = player:getVar("gotitallCS");
    local artsAccepted = player:getQuestStatus(AHT_URHGAN, ARTS_AND_CRAFTS) == QUEST_ACCEPTED
        and bit.band(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 3)) == 0;

    -- Active Got It All steps win; Arts must sit above the completed-default
    -- so players who finished Got It All can still set bit 4 (event 513).
    if (gotItAllProg == 1) then
       player:startEvent(0x0219);
    elseif (gotItAllProg == 2) then
       player:startEvent(0x0218);
    elseif (gotItAllProg == 3) then
       player:startEvent(0x020c);
    elseif (artsAccepted) then
       player:startEvent(513);
    elseif (player:getQuestStatus(AHT_URHGAN, THE_DIE_IS_CAST) == QUEST_ACCEPTED
        and player:getVar("DieIsCast_Prog") == 0) then
       player:startEvent(592);
    elseif (player:getQuestStatus(AHT_URHGAN,GOT_IT_ALL) == QUEST_COMPLETED) then
       player:startEvent(0x0213);
    else
       player:startEvent(0x0214);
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
    if (csid == 0x0219) then
       player:setVar("gotitallCS",2);
    elseif (csid == 0x020c) then
       player:addKeyItem(VIAL_OF_LUMINOUS_WATER);
       player:messageSpecial(KEYITEM_OBTAINED,VIAL_OF_LUMINOUS_WATER);
       player:setVar("gotitallCS",4);
    elseif (csid == 513) then
       player:setVar("ArtsAndCrafts_Prog", bit.bor(player:getVar("ArtsAndCrafts_Prog"), bit.lshift(1, 3)));
    elseif (csid == 592) then
       player:setVar("DieIsCast_Prog", 1);
    end
end;

