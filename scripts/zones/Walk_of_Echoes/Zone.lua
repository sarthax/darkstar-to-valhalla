-----------------------------------
--
-- Zone: Walk_of_Echoes
--
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/missions");
require("scripts/globals/keyitems");
package.loaded["scripts/zones/Walk_of_Echoes/TextIDs"] = nil;
require("scripts/zones/Walk_of_Echoes/TextIDs");

-----------------------------------
--  onInitialize
-----------------------------------

function onInitialize(zone)
end;

-----------------------------------
-- onZoneIn
-----------------------------------

function onZoneIn(player,prevZone)
    local cs = -1;

    -- WotG46 When Wills Collide (LSB 46_When_Wills_Collide.lua)
    -- Charvar WhenWillsStatus. BCNM not wired: outro CS 2 completes.
    if (player:getCurrentMission(WOTG) == WHEN_WILLS_COLLIDE
        and player:getVar("WhenWillsStatus") == 2) then
        cs = 2;

    -- WotG51 Maiden of the Dusk (LSB 51_Maiden_of_the_Dusk.lua)
    -- Charvar MaidenOfDuskStatus.
    elseif (player:getCurrentMission(WOTG) == MAIDEN_OF_THE_DUSK) then
        local status = player:getVar("MaidenOfDuskStatus");
        if (status == 1) then
            cs = 4;
        elseif (status == 4) then
            cs = 6;
        elseif (status == 5) then
            cs = 7;
        elseif (status == 6) then
            cs = 8;
        elseif (status == 7) then
            cs = 9;
        end
    end

    return cs;
end;

-----------------------------------
-- onRegionEnter
-----------------------------------

function onRegionEnter(player,region)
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
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);

    if (csid == 2 and player:getCurrentMission(WOTG) == WHEN_WILLS_COLLIDE) then
        player:completeMission(WOTG, WHEN_WILLS_COLLIDE);
        player:addMission(WOTG, WHISPERS_OF_DAWN);
        player:setVar("WhenWillsStatus", 0);
        if (player:hasKeyItem(BOTTLED_PUNCH_BUG)) then
            player:delKeyItem(BOTTLED_PUNCH_BUG);
        end

    elseif (player:getCurrentMission(WOTG) == MAIDEN_OF_THE_DUSK) then
        if (csid == 4) then
            player:setVar("MaidenOfDuskStatus", 2);
        elseif (csid == 6) then
            player:setVar("MaidenOfDuskStatus", 5);
            player:setPos(-700.063, -17.6, -331.903, 64, 182);
        elseif (csid == 7) then
            player:setVar("MaidenOfDuskStatus", 6);
            player:setPos(-700.063, -17.6, -331.903, 64, 182);
        elseif (csid == 8) then
            player:setVar("MaidenOfDuskStatus", 7);
            player:setPos(-700.063, -17.6, -331.903, 64, 182);
        elseif (csid == 9) then
            player:completeMission(WOTG, MAIDEN_OF_THE_DUSK);
            player:addMission(WOTG, WHERE_IT_ALL_BEGAN);
            player:setVar("MaidenOfDuskStatus", 0);
            if (player:hasKeyItem(MOONSHADE_EARRING) == false) then
                player:addKeyItem(MOONSHADE_EARRING);
                player:messageSpecial(KEYITEM_OBTAINED, MOONSHADE_EARRING);
            end
        end
    end
end;
