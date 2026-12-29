-----------------------------------
-- Area: Mount Zhayolm
-- NPC:  11 (blank ???)
-- Starts and Finishes: Rock Bottom
-- !pos 838.243 -14.475 231.871 61
-- Events from LSB ee1f794 Rock_Bottom.lua
-----------------------------------
package.loaded["scripts/zones/Mount_Zhayolm/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Mount_Zhayolm/TextIDs");

local PICKAXE = 605;
local MYTHRIL_PICK = 16651;
local MYTHRIL_PICK_HQ = 16670;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(AHT_URHGAN, ROCK_BOTTOM) ~= QUEST_ACCEPTED) then
        return;
    end

    local prog = player:getVar("RockBottom_Prog");

    if (prog == 1 and trade:hasItemQty(PICKAXE, 1) and trade:getItemCount() == 1) then
        player:startEvent(8);
    elseif (prog == 2 and player:needToZone() == false
        and trade:getItemCount() == 1
        and (trade:hasItemQty(MYTHRIL_PICK, 1) or trade:hasItemQty(MYTHRIL_PICK_HQ, 1))) then
        player:startEvent(9, trade:getItemId());
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(AHT_URHGAN, ROCK_BOTTOM);

    if (status == QUEST_AVAILABLE) then
        player:startEvent(7);
    else
        player:messageSpecial(NOTHING_HAPPENS);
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
        player:setVar("RockBottom_Prog", 1);
        player:addQuest(AHT_URHGAN, ROCK_BOTTOM);
    elseif (csid == 8) then
        player:setVar("RockBottom_Prog", 2);
        player:needToZone(true);
    elseif (csid == 9) then
        player:tradeComplete();
        player:setVar("RockBottom_Prog", 0);
        if (player:hasKeyItem(MAP_OF_MOUNT_ZHAYOLM)) then
            player:addGil(2000);
            player:messageSpecial(GIL_OBTAINED, 2000);
        else
            npcUtil.giveKeyItem(player, MAP_OF_MOUNT_ZHAYOLM);
        end
        player:completeQuest(AHT_URHGAN, ROCK_BOTTOM);
    end
end;
