-----------------------------------
--
-- Zone: Throne_Room_[S] (156)
--
-----------------------------------
package.loaded["scripts/zones/Throne_Room_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/missions");
require("scripts/zones/Throne_Room_[S]/TextIDs");

-----------------------------------
-- onInitialize
-----------------------------------

function onInitialize(zone)
end;

-----------------------------------
-- onZoneIn
-----------------------------------

function onZoneIn(player,prevZone)
    local cs = -1;
    if (player:getXPos() == 0 and player:getYPos() == 0 and player:getZPos() == 0) then
        player:setPos(114.308,-7.639,0.022,128);
    end

    -- WotG37 Darkness Descends (LSB: scripts/missions/wotg/37_Darkness_Descends.lua)
    -- Charvar DarknessDescendsStatus (never MissionStatus).
    -- BCNM Darkness Descends not wired in DSP; after intro CS, advance to
    -- outro so the mission can complete into Adieu, Lilisette.
    if (player:getCurrentMission(WOTG) == DARKNESS_DESCENDS) then
        local status = player:getVar("DarknessDescendsStatus");
        if (status == 0) then
            cs = 8;
        elseif (status == 2) then
            cs = 10;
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

    if (csid == 8 and player:getCurrentMission(WOTG) == DARKNESS_DESCENDS) then
        -- LSB sets Status=1 then BCNM win → Status=2. No BCNM yet: skip to outro.
        player:setVar("DarknessDescendsStatus", 2);
        player:setPos(-90.854, -5.75, -0.009, 129, 156);
    elseif (csid == 10 and player:getCurrentMission(WOTG) == DARKNESS_DESCENDS) then
        player:completeMission(WOTG, DARKNESS_DESCENDS);
        player:addMission(WOTG, ADIEU__LILISETTE);
        player:setVar("DarknessDescendsStatus", 0);
    end
end;
