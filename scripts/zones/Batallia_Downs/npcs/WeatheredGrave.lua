-----------------------------------
-- Area: Batallia Downs
-- NPC: Weathered Gravestone (17207891)
-- Ported from LandSandBoat ee1f794
-----------------------------------
require("scripts/globals/missions");

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
    -- WotG mission 29
    if (player:getCurrentMission(WOTG) == A_HAWK_IN_REPOSE and player:getVar("Wotg29Status") == 1 and trade:hasItemQty(956, 1) and trade:getItemCount() == 1) then
        player:startEvent(503, 0, 23, 1753, 0, 0, 0, 1, 3871);
        return;
    end
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 29
    if (player:getCurrentMission(WOTG) == A_HAWK_IN_REPOSE and player:getVar("Wotg29Status") == 0) then
        player:startEvent(502, 105, 2, 300000, 0, 0, 0, 1, 22262);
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
    -- WotG mission 29
    if (csid == 502 and player:getCurrentMission(WOTG) == A_HAWK_IN_REPOSE) then
        player:setVar("Wotg29Status", 1);
    end
    -- WotG mission 29
    if (csid == 503 and player:getCurrentMission(WOTG) == A_HAWK_IN_REPOSE) then
        player:tradeComplete();
        player:completeMission(WOTG, A_HAWK_IN_REPOSE);
        player:addMission(WOTG, THE_BATTLE_OF_XARCABARD);
        player:setVar("Wotg29Status", 0);
    end
end;
