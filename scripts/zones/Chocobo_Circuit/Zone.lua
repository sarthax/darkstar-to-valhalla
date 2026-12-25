-----------------------------------
-- 
-- Zone: Chocobo_Circuit
-- 
-----------------------------------

require("scripts/globals/settings");
local pads = require("scripts/globals/chocobo_racing/pads");
package.loaded["scripts/zones/Chocobo_Circuit/TextIDs"] = nil;
require("scripts/zones/Chocobo_Circuit/TextIDs");

-----------------------------------
--  onInitialize
-----------------------------------

function onInitialize(zone)
    pads.register(zone);
end;

-----------------------------------
-- onZoneIn
-----------------------------------

function onZoneIn(player,prevZone)
    local cs = -1;

    pads.zoneIn(player, prevZone);

    if (player:getXPos() == 0 and player:getYPos() == 0 and player:getZPos() == 0) then
        player:setPos(-59, -14, -124, 188);
    end

    return cs;
end;

-----------------------------------
-- onRegionEnter          
-----------------------------------

function onRegionEnter(player,region)
    pads.enter(player, region:GetRegionID());
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    pads.eventUpdate(player, csid);
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

