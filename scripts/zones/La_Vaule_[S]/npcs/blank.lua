-----------------------------------
-- Area: La Vaule [S]
-- NPC:  blank (fork dawndrop / misc)
-- WotG50 Fork in the Road: 17126193 @ 294.981,3.496,-217.001 (sql/npc_list.sql)
-- CS/KI from LSB 50_Fork_in_the_Road.lua
-----------------------------------
package.loaded["scripts/zones/La_Vaule_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/La_Vaule_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");
require("scripts/globals/wotg_fork");

local FORK_NPC = 17126193;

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
        and player:hasKeyItem(LA_VAULE_DAWNDROP) == false) then
        player:startEvent(5, 85, 23, 1756, 0, 85, 1, 0, 0);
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
    if (csid == 5 and player:getCurrentMission(WOTG) == FORK_IN_THE_ROAD) then
        player:addKeyItem(LA_VAULE_DAWNDROP);
        player:messageSpecial(KEYITEM_OBTAINED, LA_VAULE_DAWNDROP);
        wotg_fork.afterDawndrop(player);
    end
end;
