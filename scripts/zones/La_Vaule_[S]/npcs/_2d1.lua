-----------------------------------
-- Area: La Vaule [S]
-- NPC:  Reinforced Gateway (_2d1)
-- !pos -114.386 -3.599 -179.804 85
-- WotG07 Purple, The New Black entry (LSB 07_Purple_The_New_Black)
-- npc id 17126106 from sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/La_Vaule_[S]/TextIDs"] = nil;
package.loaded["scripts/globals/bcnm"] = nil;
-----------------------------------

require("scripts/zones/La_Vaule_[S]/TextIDs");
require("scripts/globals/bcnm");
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
    if (player:getCurrentMission(WOTG) == PURPLE_THE_NEW_BLACK and player:getVar("PurpleTheNewBlack") == 0) then
        -- LSB CS 2 args (MAX_UINT32 - 207616 == 0xFFFD74C0)
        player:startEvent(2, 85, 3456, 0xFFFD74C0, 1525, 0, 19550816, 0, 0);
    elseif (EventTriggerBCNM(player,npc)) then
        return;
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    if (EventUpdateBCNM(player,csid,option)) then
        return;
    end
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    if (csid == 2) then
        player:setVar("PurpleTheNewBlack", 1);
    elseif (EventFinishBCNM(player,csid,option)) then
        return;
    end
end;
