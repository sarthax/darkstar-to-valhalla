-----------------------------------
-- Area: Batallia Downs [S]
-- NPC:  ??? (_qm5)
-- npc id 17122196 (sql/npc_list.sql)
-- WotG14 reclaim Jeunoan Flag (LSB 14_A_Nation_on_the_Brink CS 5)
-----------------------------------
package.loaded["scripts/zones/Batallia_Downs_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Batallia_Downs_[S]/TextIDs");
require("scripts/globals/missions");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:hasCompletedMission(WOTG, A_NATION_ON_THE_BRINK) and player:getVar("NationFlagUnclaimed") == 1) then
        player:startEvent(5, 84);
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
    if (csid == 5 and option == 1) then
        if (player:getFreeSlotsCount() > 0) then
            player:addItem(184); -- jeunoan_flag (sql/item_basic.sql)
            player:messageSpecial(ITEM_OBTAINED, 184);
            player:setVar("NationFlagUnclaimed", 0);
        end
    end
end;
