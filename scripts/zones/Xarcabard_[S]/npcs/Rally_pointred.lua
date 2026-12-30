-----------------------------------
-- Area: Xarcabard [S]
-- NPC: Rally Point: Red (17339218)
-- Keep #176 handlers (M30/34/39); add M32 Storm's Crescendo CS 23 alongside.
-----------------------------------
package.loaded["scripts/zones/Xarcabard_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Xarcabard_[S]/TextIDs");
require("scripts/globals/missions");

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 30 (#176)
    if (player:getCurrentMission(WOTG) == THE_BATTLE_OF_XARCABARD and player:getVar("Wotg30Status") == 1) then
        player:startEvent(18, 0, 5, 0, 0, 0, 0, 0, 1);
        return;
    end
    -- WotG32 Storm's Crescendo (#113)
    if (player:getCurrentMission(WOTG) == STORM_S_CRESCENDO and player:getVar("StormsCrescendo") == 3) then
        player:startEvent(23, 137, 5);
        return;
    end
    -- WotG mission 34 (#176)
    if (player:getCurrentMission(WOTG) == THE_HUNTER_ENSNARED) then
        player:startEvent(24, 137, 23, 1756, 0, 65863679, 8553890, 4095, 0);
        return;
    end
    -- WotG mission 39 (#176)
    if (player:getCurrentMission(WOTG) == BY_THE_FADING_LIGHT) then
        player:startEvent(41, 137, 0, 0, 7);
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
    if (csid == 18 and player:getCurrentMission(WOTG) == THE_BATTLE_OF_XARCABARD) then
        player:completeMission(WOTG, THE_BATTLE_OF_XARCABARD);
        player:addMission(WOTG, PRELUDE_TO_A_STORM);
        player:setVar("Wotg30Status", 0);
    elseif (csid == 23) then
        player:setVar("StormsCrescendo", 4);
        player:setPos(-105.798, -25.522, -53.499, 176, 137);
    elseif (csid == 24 and player:getCurrentMission(WOTG) == THE_HUNTER_ENSNARED) then
        player:completeMission(WOTG, THE_HUNTER_ENSNARED);
        player:addMission(WOTG, FLIGHT_OF_THE_LION);
    elseif (csid == 41 and player:getCurrentMission(WOTG) == BY_THE_FADING_LIGHT) then
        player:completeMission(WOTG, BY_THE_FADING_LIGHT);
        player:addMission(WOTG, EDGE_OF_EXISTENCE);
    end
end;
