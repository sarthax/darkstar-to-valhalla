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
require("scripts/globals/keyitems");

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

    -- WotG mission 36 (#176)
    if (cs == -1 and player:getCurrentMission(WOTG) == FALL_OF_THE_HAWK) then
        cs = 4;
    end

    -- WotG33 Into the Beast's Maw (LSB 33_Into_the_Beasts_Maw)
    if (cs == -1 and player:getCurrentMission(WOTG) == INTO_THE_BEAST_S_MAW) then
        local status = player:getVar("IntoTheBeastsMaw");
        if (status == 0) then
            cs = 1;
        elseif (status == 2) then
            cs = 14;
        elseif (status == 3) then
            cs = 15;
        elseif (status == 5) then
            cs = 3; -- post-Ghoyu complete; status 5 from instance TODO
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
    if (csid == 14 and option == 5) then
        player:updateEvent(138, 23, 1756, 0, 0, 0, 0, 0);
    end
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- WotG mission 36 (#176)
    if (csid == 4 and player:getCurrentMission(WOTG) == FALL_OF_THE_HAWK) then
        player:completeMission(WOTG, FALL_OF_THE_HAWK);
        player:addMission(WOTG, DARKNESS_DESCENDS);
    elseif (csid == 1) then
        player:setVar("IntoTheBeastsMaw", 1);
    elseif (csid == 14) then
        player:setVar("IntoTheBeastsMaw", 3);
        player:setPos(183.405, -24.041, 100.041, 126, 138);
    elseif (csid == 15) then
        player:addKeyItem(DISTRESS_SIGNAL_FLARE);
        player:messageSpecial(KEYITEM_OBTAINED, DISTRESS_SIGNAL_FLARE);
        player:setVar("IntoTheBeastsMaw", 4);
    elseif (csid == 3) then
        player:completeMission(WOTG, INTO_THE_BEAST_S_MAW);
        player:addMission(WOTG, THE_HUNTER_ENSNARED);
        player:setVar("IntoTheBeastsMaw", 0);
    end
end;
