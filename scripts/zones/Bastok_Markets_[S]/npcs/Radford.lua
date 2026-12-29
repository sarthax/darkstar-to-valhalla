-----------------------------------
-- Area: Bastok Markets [S]
-- NPC: Radford (17134242)
-- Ported from LandSandBoat ee1f794
-----------------------------------
package.loaded["scripts/zones/Bastok_Markets_[S]/TextIDs"] = nil;
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/zones/Bastok_Markets_[S]/TextIDs");

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 12
    if (player:getCurrentMission(WOTG) == AFFAIRS_OF_STATE and player:getVar("Wotg12Status") == 0) then
        player:startEvent(175, 2, 27, 0, 0, 0, 0, 1, 4095);
        return;
    end
    -- WotG mission 12
    if (player:getCurrentMission(WOTG) == AFFAIRS_OF_STATE and player:getVar("Wotg12Status") == 1) then
        if (player:getVar("Wotg12WindurstFirst") == 0) then
            player:startEvent(177, 87, 55, 0, 0, 0, 0, 1, 4095);
        else
            player:startEvent(176, 3, 75, 1, 0, 0, 0, 4095, 0);
        end
        return;
    end
    -- WotG mission 13
    if (player:getCurrentMission(WOTG) == BORNE_BY_THE_WIND) then
        player:startEvent(177, 87, 23);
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
    -- WotG mission 12
    if (csid == 175 and player:getCurrentMission(WOTG) == AFFAIRS_OF_STATE) then
        player:setVar("Wotg12Status", 1);
    end
    -- WotG mission 12
    if (csid == 176 and player:getCurrentMission(WOTG) == AFFAIRS_OF_STATE) then
        player:addKeyItem(COUNT_BORELS_LETTER);
        player:messageSpecial(KEYITEM_OBTAINED, COUNT_BORELS_LETTER);
        player:completeMission(WOTG, AFFAIRS_OF_STATE);
        player:addMission(WOTG, BORNE_BY_THE_WIND);
        player:setVar("Wotg12Status", 0);
        player:setVar("Wotg12WindurstFirst", 0);
    end
end;
