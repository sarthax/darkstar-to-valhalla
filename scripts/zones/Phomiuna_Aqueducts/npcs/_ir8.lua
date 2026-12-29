-----------------------------------
-- Area: Phomiuna_Aqueducts
-- NPC:  _ir8 (Iron Gate)
-- !pos 20 -1.5 50 27
-- Ported from LSB ee1f794; trade/trigger pattern matches DSP _ir7
-----------------------------------
package.loaded["scripts/zones/Phomiuna_Aqueducts/TextIDs"] = nil;
-----------------------------------
require("scripts/globals/status");
require("scripts/zones/Phomiuna_Aqueducts/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    if (player:getZPos() > 50 and npc:getAnimation() == 9) then -- locked side, gate closed
        if (trade:hasItemQty(1660,1) and trade:getItemCount() == 1) then -- Bronze Key
            player:tradeComplete();
            npc:openDoor(15);
        elseif ((trade:hasItemQty(1115,1) or trade:hasItemQty(1023,1) or trade:hasItemQty(1022,1)) and trade:getItemCount() == 1 and player:getMainJob() == JOBS.THF) then
            -- skeleton key / living key / thief's tools as THF main
            player:tradeComplete();
            npc:openDoor(15);
        end
    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    if (player:getZPos() <= 50) then
        npc:openDoor(15); -- free side
    elseif (npc:getAnimation() == 9) then
        player:messageSpecial(DOOR_LOCKED,1660);
    end
    return 1;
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
