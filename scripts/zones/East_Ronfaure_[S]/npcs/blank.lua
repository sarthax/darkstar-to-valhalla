-----------------------------------
-- Area: East Ronfaure [S]
-- NPC: blank (17109848, Cait Sith; LSB blank_cait)
-- Ported from LandSandBoat ee1f794
-----------------------------------
package.loaded["scripts/zones/East_Ronfaure_[S]/TextIDs"] = nil;
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/zones/East_Ronfaure_[S]/TextIDs");

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 49
    if (player:getCurrentMission(WOTG) == CAIT_IN_THE_WOODS and npc:getID() == 17109848) then
        player:startEvent(16, 81, 300, 200, 100, 0, 7405585, 0, 22292);
        return;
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
    -- WotG mission 49
    if (csid == 16 and player:getCurrentMission(WOTG) == CAIT_IN_THE_WOODS) then
        player:addKeyItem(RONFAURE_DAWNDROP);
        player:messageSpecial(KEYITEM_OBTAINED, RONFAURE_DAWNDROP);
        player:completeMission(WOTG, CAIT_IN_THE_WOODS);
        player:addMission(WOTG, FORK_IN_THE_ROAD);
    end
end;
