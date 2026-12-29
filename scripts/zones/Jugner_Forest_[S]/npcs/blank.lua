-----------------------------------
-- Area: Jugner Forest [S]
-- NPC:  blank
-- WotG50 Fork in the Road: 17114039 @ 46.333,0.189,309.025 (sql/npc_list.sql)
-- CS 7 / JUGNER_DAWNDROP from LSB 50_Fork_in_the_Road.lua
-----------------------------------
package.loaded["scripts/zones/Jugner_Forest_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Jugner_Forest_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");
require("scripts/globals/wotg_fork");

local FORK_NPC = 17114039;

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
        and player:hasKeyItem(JUGNER_DAWNDROP) == false) then
        player:startEvent(7, 82, 0, 0, 0, 0, 7340037, 0, 0);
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
    if (csid == 7 and player:getCurrentMission(WOTG) == FORK_IN_THE_ROAD) then
        player:addKeyItem(JUGNER_DAWNDROP);
        player:messageSpecial(KEYITEM_OBTAINED, JUGNER_DAWNDROP);
        wotg_fork.afterDawndrop(player);
    end
end;
