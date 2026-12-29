-----------------------------------
-- Area: Grauberg [S]
-- NPC:  qm3 (???)
-- Involved in: Message on the Winds
-- !pos 439.398 -40.221 79.386 89
-- Events from LSB ee1f794 Message_on_the_Winds.lua
-----------------------------------
package.loaded["scripts/zones/Grauberg_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/zones/Grauberg_[S]/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(CRYSTAL_WAR, MESSAGE_ON_THE_WINDS) == QUEST_ACCEPTED
        and player:getVar("MessageOnWinds_Prog") == 3) then
        player:startEvent(3);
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
    if (csid == 3) then
        player:setVar("MessageOnWinds_Prog", 4);
    end
end;
