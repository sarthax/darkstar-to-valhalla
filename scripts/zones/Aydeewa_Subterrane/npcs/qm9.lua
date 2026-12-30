-----------------------------------
-- Area: Aydeewa Subterrane
-- NPC:  qm9 (???)
-- Involved in: What Friends Are For
-- !pos -405.888 6.514 -440.237 68
-- Events from LSB ee1f794 What_Friends_Are_For.lua
-----------------------------------
package.loaded["scripts/zones/Aydeewa_Subterrane/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Aydeewa_Subterrane/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getQuestStatus(AHT_URHGAN, WHAT_FRIENDS_ARE_FOR) == QUEST_ACCEPTED
        and player:getVar("WhatFriends_Prog") == 3
        and player:hasKeyItem(POT_OF_TSETSEROONS_STEW)) then
        player:startEvent(8);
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
    if (csid == 8) then
        player:setVar("WhatFriends_Prog", 4);
        player:delKeyItem(POT_OF_TSETSEROONS_STEW);
        if (option == 1) then
            npcUtil.giveKeyItem(player, MAP_OF_AYDEEWA_SUBTERRANE);
        end
    end
end;
