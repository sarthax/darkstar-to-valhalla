-----------------------------------
-- Area: Bastok Markets [S]
-- NPC:  ScarredShark
-- Starts and Finishes: Hammering Hearts
-- !pos -233.989 -2.000 67.638 87
-- Events from LSB ee1f794 Hammering_Hearts.lua
-----------------------------------
package.loaded["scripts/zones/Bastok_Markets_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/quests");
require("scripts/globals/npc_util");
require("scripts/zones/Bastok_Markets_[S]/TextIDs");

local HEAVY_QUADAV_CHESTPLATE = 2504;
local HEAVY_QUADAV_BACKPLATE = 2505;
local TRAINEE_HAMMER = 18855;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(CRYSTAL_WAR, HAMMERING_HEARTS) == QUEST_ACCEPTED
        and player:getVar("HammeringHearts_Prog") == 0
        and trade:hasItemQty(HEAVY_QUADAV_CHESTPLATE, 1)
        and trade:hasItemQty(HEAVY_QUADAV_BACKPLATE, 1)
        and trade:getItemCount() == 2) then
        player:startEvent(41);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local status = player:getQuestStatus(CRYSTAL_WAR, HAMMERING_HEARTS);
    local prog = player:getVar("HammeringHearts_Prog");

    if (status == QUEST_AVAILABLE) then
        player:startEvent(40);
    elseif (status == QUEST_ACCEPTED and prog == 0) then
        player:startEvent(43); -- reminder
    elseif (status == QUEST_ACCEPTED and prog == 1) then
        if (player:needToZone()) then
            player:startEvent(44);
        else
            player:startEvent(42); -- complete
        end
    else
        player:startEvent(45); -- completed default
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
    if (csid == 40 and option == 0) then
        player:addQuest(CRYSTAL_WAR, HAMMERING_HEARTS);
    elseif (csid == 41) then
        player:confirmTrade();
        player:setVar("HammeringHearts_Prog", 1);
        player:needToZone(true);
    elseif (csid == 42) then
        if (npcUtil.giveItem(player, TRAINEE_HAMMER)) then
            player:setVar("HammeringHearts_Prog", 0);
            player:completeQuest(CRYSTAL_WAR, HAMMERING_HEARTS);
        end
    end
end;
