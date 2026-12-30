-----------------------------------
-- Area: Grauberg [S]
-- NPC:  ??? (npc_list name "???"; LSB entity qm2)
-- Involved in: The Fumbling Friar
-- !pos 79.876 -1.169 457.219 89
-- From LSB ee1f794 The_Fumbling_Friar.lua (qm2)
-- Script name must match npc_list name for DSP lookup.
-----------------------------------
package.loaded["scripts/zones/Grauberg_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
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
    if (player:getQuestStatus(CRYSTAL_WAR, THE_FUMBLING_FRIAR) == QUEST_ACCEPTED
        and player:hasKeyItem(ORNATE_PACKAGE) == false) then
        npcUtil.giveKeyItem(player, ORNATE_PACKAGE);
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
end;
