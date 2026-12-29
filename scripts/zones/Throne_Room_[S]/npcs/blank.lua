-----------------------------------
-- Area: Throne Room [S]
-- NPC:  blank
-- npc id 17416316 (sql/npc_list.sql)
-- WotG50 Fork in the Road CS 15 / THRONE_ROOM_DAWNDROP
-----------------------------------
package.loaded["scripts/zones/Throne_Room_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Throne_Room_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");
require("scripts/globals/wotg_fork");

local FORK_NPC = 17416316;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (npc:getID() == FORK_NPC
        and player:getCurrentMission(WOTG) == FORK_IN_THE_ROAD
        and player:hasKeyItem(THRONE_ROOM_DAWNDROP) == false) then
        player:startEvent(15, 156, 23, 1756, 0, 156, 2, 0, 0);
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
    if (csid == 15 and player:getCurrentMission(WOTG) == FORK_IN_THE_ROAD) then
        player:addKeyItem(THRONE_ROOM_DAWNDROP);
        player:messageSpecial(KEYITEM_OBTAINED, THRONE_ROOM_DAWNDROP);
        wotg_fork.afterDawndrop(player);
    end
end;
