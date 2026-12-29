-----------------------------------
-- Area: Metalworks
-- NPC:  Romualdo
-- Involved in Quest: Stamp Hunt
-- Starts: Message on the Winds (pre-log talk)
-- !pos 133 -19 -36 237
-- Message events 952/953 from LSB ee1f794 Message_on_the_Winds.lua
-----------------------------------
package.loaded["scripts/zones/Metalworks/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Metalworks/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local StampHunt = player:getQuestStatus(BASTOK,STAMP_HUNT);
    local messageStatus = player:getQuestStatus(CRYSTAL_WAR, MESSAGE_ON_THE_WINDS);
    local messageProg = player:getVar("MessageOnWinds_Prog");
    local messagePost = player:getVar("MessageOnWinds_PostCS");

    -- Existing Stamp Hunt dialog wins first
    if (StampHunt == QUEST_ACCEPTED and player:getMaskBit(player:getVar("StampHunt_Mask"),4) == false) then
        player:startEvent(0x02d6);
    elseif (messageStatus == QUEST_AVAILABLE and messageProg == 0 and player:getMainLvl() >= 20) then
        player:startEvent(952);
    elseif (messageStatus == QUEST_COMPLETED and messagePost == 1) then
        player:startEvent(953);
    else
        player:startEvent(0x02c1);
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
    if (csid == 0x02d6) then
        player:setMaskBit(player:getVar("StampHunt_Mask"),"StampHunt_Mask",4,true);
    elseif (csid == 952) then
        player:setVar("MessageOnWinds_Prog", 1); -- not in log yet
    elseif (csid == 953) then
        player:setVar("MessageOnWinds_PostCS", 2);
    end
end;
