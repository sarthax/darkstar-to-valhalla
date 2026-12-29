-----------------------------------
--
-- Zone: Xarcabard_[S] (137)
--
-----------------------------------
package.loaded["scripts/zones/Xarcabard_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/zones/Xarcabard_[S]/TextIDs");
require("scripts/globals/voidwalker");

require("scripts/globals/missions");

-----------------------------------
-- onInitialize
-----------------------------------

function onInitialize(zone)
    voidwalker.zoneOnInit(zone);
end;

-----------------------------------
-- onZoneIn
-----------------------------------

function onZoneIn(player,prevZone)
    local cs = -1;
    if (player:getXPos() == 0 and player:getYPos() == 0 and player:getZPos() == 0) then
        player:setPos(-414,-46.5,20,253);
    end
    -- WotG mission 30
    if (cs == -1 and player:getCurrentMission(WOTG) == THE_BATTLE_OF_XARCABARD and player:getVar("Wotg30Status") == 0) then
        cs = 17;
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
    -- WotG mission 30
    if (csid == 17 and player:getCurrentMission(WOTG) == THE_BATTLE_OF_XARCABARD) then
        player:setVar("Wotg30Status", 1);
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;
