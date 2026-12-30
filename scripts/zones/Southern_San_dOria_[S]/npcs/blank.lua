-----------------------------------
-- Area: Southern San d'Oria [S]
-- NPC:  blank
-- WotG50 Fork in the Road: 17105495 @ 89.343,0.999,99.789 (sql/npc_list.sql)
-- CS 176 / SANDORIA_DAWNDROP from LSB 50_Fork_in_the_Road.lua
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Southern_San_dOria_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");
require("scripts/globals/wotg_fork");

local FORK_NPC = 17105495;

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
        and player:hasKeyItem(SANDORIA_DAWNDROP) == false) then
        player:startEvent(176, 80, 23, 1756, 2000, 0, 0, 0, 0);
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
    if (csid == 176 and player:getCurrentMission(WOTG) == FORK_IN_THE_ROAD) then
        player:addKeyItem(SANDORIA_DAWNDROP);
        player:messageSpecial(KEYITEM_OBTAINED, SANDORIA_DAWNDROP);
        wotg_fork.afterDawndrop(player);
    end
end;
