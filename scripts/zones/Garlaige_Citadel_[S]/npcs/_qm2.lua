-----------------------------------
-- Area: Garlaige Citadel [S]
-- NPC:  _qm2 (???)
-- Involved in: The Flipside of Things
-- !pos -69.588 -1.415 57.695 164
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
    if (player:getQuestStatus(CRYSTAL_WAR, THE_FLIPSIDE_OF_THINGS) == QUEST_ACCEPTED
        and player:hasKeyItem(FIREPOWER_CASE) == false) then
        player:startEvent(7);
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
    if (csid == 7) then
        npcUtil.giveKeyItem(player, FIREPOWER_CASE);
    end
end;
