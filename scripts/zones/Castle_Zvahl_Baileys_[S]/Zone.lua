-----------------------------------
--
-- Zone: Castle_Zvahl_Baileys_[S] (138)
--
-----------------------------------
package.loaded["scripts/zones/Castle_Zvahl_Baileys_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/zones/Castle_Zvahl_Baileys_[S]/TextIDs");

require("scripts/globals/missions");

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
        player:setPos(-181.969,-35.542,19.995,254);
    end
    -- WotG mission 36
    if (cs == -1 and player:getCurrentMission(WOTG) == FALL_OF_THE_HAWK) then
        cs = 4;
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
    -- WotG mission 36
    if (csid == 4 and player:getCurrentMission(WOTG) == FALL_OF_THE_HAWK) then
        player:completeMission(WOTG, FALL_OF_THE_HAWK);
        player:addMission(WOTG, DARKNESS_DESCENDS);
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;