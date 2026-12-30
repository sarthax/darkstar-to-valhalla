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

    -- WotG mission 30 (#176)
    if (cs == -1 and player:getCurrentMission(WOTG) == THE_BATTLE_OF_XARCABARD and player:getVar("Wotg30Status") == 0) then
        cs = 17;
    end

    -- WotG31 post-Ghoyu (LSB CS 22); PreludeToAStorm==2 set by instance TODO
    if (cs == -1 and player:getCurrentMission(WOTG) == PRELUDE_TO_A_STORM and player:getVar("PreludeToAStorm") == 2) then
        cs = 22;
    elseif (cs == -1 and player:getCurrentMission(WOTG) == STORM_S_CRESCENDO) then
        local status = player:getVar("StormsCrescendo");
        if (status == 2) then
            cs = 20;
        elseif (status == 4) then
            cs = 39;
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
    if (csid == 22 and option == 13) then
        player:updateEvent(0, 23, 1756, 0, 0, 0, 0, 2);
    end
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- WotG mission 30 (#176)
    if (csid == 17 and player:getCurrentMission(WOTG) == THE_BATTLE_OF_XARCABARD) then
        player:setVar("Wotg30Status", 1);
    elseif (csid == 22) then
        player:completeMission(WOTG, PRELUDE_TO_A_STORM);
        player:addMission(WOTG, STORM_S_CRESCENDO);
        player:setVar("PreludeToAStorm", 0);
    elseif (csid == 20) then
        player:setVar("StormsCrescendo", 3);
    elseif (csid == 39) then
        player:completeMission(WOTG, STORM_S_CRESCENDO);
        player:addMission(WOTG, INTO_THE_BEAST_S_MAW);
        player:setVar("StormsCrescendo", 0);
    end
end;
