-----------------------------------
-- Area: Wajaom Woodlands
-- NPC: Giwahb Watchtower
-- !pos -339.664 -37.215 654.510 51
-- Involved: When the Bow Breaks (LSB ee1f794)
-- NPC id 16986746 → sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Wajaom_Woodlands/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Wajaom_Woodlands/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/titles");

local FRAYED_ARROW = 2462; -- sql/item_basic.sql / LSB item enum

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(AHT_URHGAN, WHEN_THE_BOW_BREAKS) == QUEST_ACCEPTED
        and trade:hasItemQty(FRAYED_ARROW, 1)
        and trade:getItemCount() == 1) then
        player:startEvent(512);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- Trade-only for When the Bow Breaks; no default dialog in LSB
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
    if (csid == 512) then
        player:tradeComplete();
        player:addTitle(GALESERPENT_GUARDIAN);
        player:addCurrency("imperial_standing", 500);
        player:messageSpecial(INCREASED_STANDING);
        player:completeQuest(AHT_URHGAN, WHEN_THE_BOW_BREAKS);
    end
end;
