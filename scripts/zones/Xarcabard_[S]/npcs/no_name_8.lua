-----------------------------------
-- Area: Xarcabard [S]
-- NPC:  no_name_8 (fork dawndrop)
-- npc id 17339038 (sql/npc_list.sql); pos fixed to LSB -108.315,-25.605,-52.978
-- WotG50 Fork in the Road CS 42 / XARCABARD_DAWNDROP
-----------------------------------
package.loaded["scripts/zones/Xarcabard_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Xarcabard_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");
require("scripts/globals/wotg_fork");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == FORK_IN_THE_ROAD and player:hasKeyItem(XARCABARD_DAWNDROP) == false) then
        player:startEvent(42, 137, 23, 2964, 2000, 66584575, 5941395, 4095, 0);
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
    if (csid == 42 and player:getCurrentMission(WOTG) == FORK_IN_THE_ROAD) then
        player:addKeyItem(XARCABARD_DAWNDROP);
        player:messageSpecial(KEYITEM_OBTAINED, XARCABARD_DAWNDROP);
        wotg_fork.afterDawndrop(player);
    end
end;
