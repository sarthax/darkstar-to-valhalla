-----------------------------------
-- Area: Batallia Downs [S]
-- NPC:  Thorben
-- Starts and Finishes: Lost in Translocation
-- !pos 175.346 8.038 -419.244 84
-- Events from LSB ee1f794 Lost_in_Translocation.lua
-----------------------------------
package.loaded["scripts/zones/Batallia_Downs_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Batallia_Downs_[S]/TextIDs");

local function getNumMapPieces(player)
    local n = 0;
    if (player:hasKeyItem(LEFT_MAP_PIECE)) then n = n + 1; end
    if (player:hasKeyItem(MIDDLE_MAP_PIECE)) then n = n + 1; end
    if (player:hasKeyItem(RIGHT_MAP_PIECE)) then n = n + 1; end
    return n;
end;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(CRYSTAL_WAR, LOST_IN_TRANSLOCATION);

    if (status == QUEST_AVAILABLE) then
        player:startEvent(103);
    elseif (status == QUEST_ACCEPTED) then
        local numPieces = getNumMapPieces(player);
        if (numPieces == 3) then
            player:startEvent(107);
        elseif (player:getVar("LostInTrans_Option") == 1) then
            player:startEvent(106);
        elseif (numPieces > 0) then
            player:startEvent(105);
        else
            player:startEvent(104);
        end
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
    if (csid == 103) then
        player:addQuest(CRYSTAL_WAR, LOST_IN_TRANSLOCATION);
    elseif (csid == 105) then
        player:setVar("LostInTrans_Option", 1);
    elseif (csid == 107) then
        player:delKeyItem(LEFT_MAP_PIECE);
        player:delKeyItem(MIDDLE_MAP_PIECE);
        player:delKeyItem(RIGHT_MAP_PIECE);
        player:setVar("LostInTrans_Option", 0);
        player:addExp(2000);
        player:addGil(2000);
        player:messageSpecial(GIL_OBTAINED, 2000);
        npcUtil.giveKeyItem(player, MAP_OF_GRAUBERG);
        player:completeQuest(CRYSTAL_WAR, LOST_IN_TRANSLOCATION);
    end
end;
