-----------------------------------
-- Area: Upper Jeuno
-- NPC:  Inconspicuous Door
-- Involved in AMK: Hasten! In a Jam in Jeuno?
-- !pos -15.360 0.003 68.850 244
-- npc id 17776877 (sql/npc_list.sql)
-- LSB: scripts/missions/amk/03_Hasten_In_a_Jam_in_Jeuno.lua @ ee1f794
-----------------------------------
package.loaded["scripts/zones/Upper_Jeuno/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Upper_Jeuno/TextIDs");
require("scripts/globals/settings");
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
    -- LSB CS 10178
    if (ENABLE_AMK == 1
        and player:getCurrentMission(AMK) == HASTEN_IN_A_JAM_IN_JEUNO) then
        player:startEvent(10178);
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
    if (csid == 10178
        and player:getCurrentMission(AMK) == HASTEN_IN_A_JAM_IN_JEUNO) then
        player:completeMission(AMK, HASTEN_IN_A_JAM_IN_JEUNO);
        player:addMission(AMK, WELCOME_TO_MY_DECREPIT_DOMICILE);
    end
end;
