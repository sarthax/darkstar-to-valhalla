-----------------------------------
-- Area: Walk of Echoes
-- NPC:  blank
-- npc id 17523319 (sql/npc_list.sql)
-- WotG50 Fork in the Road CS 10 / WALK_OF_ECHOES_DAWNDROP
-----------------------------------
package.loaded["scripts/zones/Walk_of_Echoes/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Walk_of_Echoes/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");
require("scripts/globals/wotg_fork");

local FORK_NPC = 17523319;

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
        and player:hasKeyItem(WALK_OF_ECHOES_DAWNDROP) == false) then
        player:startEvent(10, 182, 23, 1756, 0, 0, 0, 1984, 1);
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
    if (csid == 10 and player:getCurrentMission(WOTG) == FORK_IN_THE_ROAD) then
        player:addKeyItem(WALK_OF_ECHOES_DAWNDROP);
        player:messageSpecial(KEYITEM_OBTAINED, WALK_OF_ECHOES_DAWNDROP);
        wotg_fork.afterDawndrop(player);
    end
end;
