-----------------------------------
--  Area: Attohwa Chasm
--  NPC:  Cradle_of_Rebirth
-- CoP 3-3 Road Forks mimeo feathers (LSB 3_3_The_Road_Forks CS 2)
-----------------------------------
package.loaded["scripts/zones/Attohwa_Chasm/TextIDs"] = nil;
-------------------------------------

require("scripts/zones/Attohwa_Chasm/TextIDs");
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/missions");

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
    -- Trade Flaxen Pouch
    if (trade:hasItemQty(1777,1) and trade:getItemCount() == 1) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED, 1778); -- Parradamo Stones
        else
            player:tradeComplete();
            player:addItem(1778);
            player:messageSpecial(ITEM_OBTAINED, 1778); -- Parradamo Stones
        end
    end
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
    if (player:hasKeyItem(MIMEO_JEWEL)==true) then
        -- LSB: progressEvent(2) with jewel; finish swaps to feathers
        player:startEvent(2);
    else
        player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
    if (csid == 2 and player:hasKeyItem(MIMEO_JEWEL)) then
        player:delKeyItem(MIMEO_JEWEL);
        player:messageSpecial(KEYITEM_LOST,MIMEO_JEWEL);
        player:addKeyItem(MIMEO_FEATHER);
        player:messageSpecial(KEYITEM_OBTAINED, MIMEO_FEATHER);
        player:addKeyItem(SECOND_MIMEO_FEATHER);
        player:messageSpecial(KEYITEM_OBTAINED, SECOND_MIMEO_FEATHER);
        player:addKeyItem(THIRD_MIMEO_FEATHER);
        player:messageSpecial(KEYITEM_OBTAINED, THIRD_MIMEO_FEATHER);
    end
end;
