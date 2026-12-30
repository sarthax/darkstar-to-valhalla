-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Lathuya
-- !pos -95.081 -6 31.638 50
-- Involved: Omens (BLU AF2) — LSB ee1f794 CSIDs 714-716, 771
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/globals/titles");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

local MAGUS_CHARUQS = 15684; -- sql/item_basic.sql

-----------------------------------
-- onTrade Action
-----------------------------------
function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------
function onTrigger(player,npc)
    local omens = player:getQuestStatus(AHT_URHGAN,OMENS);
    local prog = player:getVar("Omens_Prog");

    if (omens == QUEST_ACCEPTED) then
        if (prog == 2) then
            player:startEvent(714);
        elseif (prog == 3) then
            player:startEvent(715);
        elseif (prog == 4) then
            player:startEvent(716);
        else
            player:startEvent(0x0302);
        end
    elseif (omens == QUEST_COMPLETED) then
        player:startEvent(771);
    else
        player:startEvent(0x0302);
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
    if (csid == 714) then
        player:setVar("Omens_Prog",3);
    elseif (csid == 716) then
        if (player:getFreeSlotsCount() > 0) then
            player:addItem(MAGUS_CHARUQS,1);
            player:messageSpecial(ITEM_OBTAINED,MAGUS_CHARUQS);
            player:addTitle(IMMORTAL_LION);
            player:delKeyItem(SEALED_IMMORTAL_ENVELOPE);
            player:completeQuest(AHT_URHGAN,OMENS);
            player:setVar("Omens_Prog",0);
            -- LSB: Transformations opens after zone + 60s
            player:needToZone(true);
            player:setVar("Transformations_Timer",os.time() + 60);
        else
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,MAGUS_CHARUQS);
        end
    end
end;
