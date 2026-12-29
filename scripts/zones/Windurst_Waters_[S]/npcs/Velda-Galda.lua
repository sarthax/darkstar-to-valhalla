-----------------------------------
--  Area: Windurst Waters (S)
--   NPC: Velda-Galda
--  Type: Mission NPC
-- @zone 94
-- !pos 138.631 -3.112 61.658
--
-- Auto-Script: Requires Verification (Verified by Brawndo)
-----------------------------------
package.loaded["scripts/zones/Windurst_Waters_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/zones/Windurst_Waters_[S]/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 12
    if (player:getCurrentMission(WOTG) == AFFAIRS_OF_STATE and player:getVar("Wotg12Status") == 0) then
        player:startEvent(178, 3, 2);
        return;
    end
    -- WotG mission 12
    if (player:getCurrentMission(WOTG) == AFFAIRS_OF_STATE and player:getVar("Wotg12Status") == 1) then
        if (player:getVar("Wotg12WindurstFirst") == 1) then
            player:startEvent(180, 94, 7);
        else
            player:startEvent(179, player:getCampaignAllegiance(), 0, 1);
        end
        return;
    end
    -- WotG mission 13
    if (player:getCurrentMission(WOTG) == BORNE_BY_THE_WIND) then
        player:startEvent(180, 94, 3);
        return;
    end

    player:startEvent(0x00b1);
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- WotG mission 12
    if (csid == 178 and player:getCurrentMission(WOTG) == AFFAIRS_OF_STATE) then
        player:setVar("Wotg12WindurstFirst", 1);
        player:setVar("Wotg12Status", 1);
    end
    -- WotG mission 12
    if (csid == 179 and player:getCurrentMission(WOTG) == AFFAIRS_OF_STATE) then
        player:addKeyItem(COUNT_BORELS_LETTER);
        player:messageSpecial(KEYITEM_OBTAINED, COUNT_BORELS_LETTER);
        player:completeMission(WOTG, AFFAIRS_OF_STATE);
        player:addMission(WOTG, BORNE_BY_THE_WIND);
        player:setVar("Wotg12Status", 0);
        player:setVar("Wotg12WindurstFirst", 0);
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

