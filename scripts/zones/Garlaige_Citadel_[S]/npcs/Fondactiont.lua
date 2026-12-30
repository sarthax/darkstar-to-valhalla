-----------------------------------
-- Area: Garlaige Citadel [S]
-- NPC:  Fondactiont
-- Starts and Finishes: The Fumbling Friar
-- !pos -95.210 0.000 195.616 164
-- Events from LSB ee1f794 The_Fumbling_Friar.lua
-----------------------------------
package.loaded["scripts/zones/Garlaige_Citadel_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Garlaige_Citadel_[S]/TextIDs");

local SCROLL_OF_RECALL_PASHH = 4688;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(CRYSTAL_WAR, THE_FUMBLING_FRIAR);

    -- Soft Campaign gate: bronze ribbon (LSB TODO notes brass when Campaign exists)
    if (status == QUEST_AVAILABLE
        and player:hasKeyItem(BRONZE_RIBBON_OF_SERVICE)
        and player:getMainLvl() >= 30) then
        player:startEvent(26);
    elseif (status == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ORNATE_PACKAGE)) then
            player:startEvent(28); -- complete
        else
            player:startEvent(27); -- reminder
        end
    elseif (status == QUEST_COMPLETED) then
        player:startEvent(29);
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
    if (csid == 26) then
        player:addQuest(CRYSTAL_WAR, THE_FUMBLING_FRIAR);
    elseif (csid == 28) then
        if (npcUtil.giveItem(player, SCROLL_OF_RECALL_PASHH)) then
            player:delKeyItem(ORNATE_PACKAGE);
            player:completeQuest(CRYSTAL_WAR, THE_FUMBLING_FRIAR);
        end
    end
end;
