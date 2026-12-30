-----------------------------------
--
-- Zone: Beaucedine_Glacier_[S] (136)
--
-----------------------------------
package.loaded["scripts/zones/Beaucedine_Glacier_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/zones/Beaucedine_Glacier_[S]/TextIDs");
require("scripts/globals/voidwalker");
require("scripts/globals/keyitems");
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
        player:setPos(-180,-81.85,280,44);
    end

    -- WotG mission 17 (#176)
    if (cs == -1 and player:getCurrentMission(WOTG) == NORTHLAND_EXPOSURE) then
        cs = 13;
    end
    -- WotG mission 22 (#176)
    if (cs == -1 and player:getCurrentMission(WOTG) == A_SANGUINARY_PRELUDE) then
        cs = 17;
    end

    -- WotG19 epilogue (LSB CS 30)
    if (cs == -1 and player:getCurrentMission(WOTG) == BETRAYAL_AT_BEAUCEDINE and player:getVar("BetrayalAtBeaucedine") == 3) then
        cs = 30;
    elseif (cs == -1 and player:getCurrentMission(WOTG) == DUNGEONS_AND_DANCERS and player:getVar("DungeonsAndDancers") == 2) then
        cs = 18;
    elseif (cs == -1 and player:getCurrentMission(WOTG) == DISTORTER_OF_TIME and player:getVar("DistorterOfTime") == 1) then
        cs = 19;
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
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    if (csid == 13 and player:getCurrentMission(WOTG) == NORTHLAND_EXPOSURE) then
        player:addKeyItem(SHADOW_BUG);
        player:messageSpecial(KEYITEM_OBTAINED, SHADOW_BUG);
        player:completeMission(WOTG, NORTHLAND_EXPOSURE);
        player:addMission(WOTG, TRAITOR_IN_THE_MIDST);
    elseif (csid == 17 and player:getCurrentMission(WOTG) == A_SANGUINARY_PRELUDE) then
        player:addKeyItem(AROMA_BUG);
        player:messageSpecial(KEYITEM_OBTAINED, AROMA_BUG);
        player:completeMission(WOTG, A_SANGUINARY_PRELUDE);
        player:addMission(WOTG, DUNGEONS_AND_DANCERS);
    elseif (csid == 30) then
        player:completeMission(WOTG, BETRAYAL_AT_BEAUCEDINE);
        player:addMission(WOTG, ON_THIN_ICE);
        player:setVar("BetrayalAtBeaucedine", 0);
    elseif (csid == 18) then
        player:completeMission(WOTG, DUNGEONS_AND_DANCERS);
        player:addMission(WOTG, DISTORTER_OF_TIME);
        player:setVar("DungeonsAndDancers", 0);
    elseif (csid == 19) then
        player:completeMission(WOTG, DISTORTER_OF_TIME);
        player:addMission(WOTG, THE_WILL_OF_THE_WORLD);
        player:setVar("DistorterOfTime", 0);
    end
end;
