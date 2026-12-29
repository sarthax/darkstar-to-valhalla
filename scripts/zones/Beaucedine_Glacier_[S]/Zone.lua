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
    -- WotG mission 17
    if (cs == -1 and player:getCurrentMission(WOTG) == NORTHLAND_EXPOSURE) then
        cs = 13;
    end
    -- WotG mission 22
    if (cs == -1 and player:getCurrentMission(WOTG) == A_SANGUINARY_PRELUDE) then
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
    -- WotG mission 17
    if (csid == 13 and player:getCurrentMission(WOTG) == NORTHLAND_EXPOSURE) then
        player:addKeyItem(SHADOW_BUG);
        player:messageSpecial(KEYITEM_OBTAINED, SHADOW_BUG);
        player:completeMission(WOTG, NORTHLAND_EXPOSURE);
        player:addMission(WOTG, TRAITOR_IN_THE_MIDST);
    end
    -- WotG mission 22
    if (csid == 17 and player:getCurrentMission(WOTG) == A_SANGUINARY_PRELUDE) then
        player:addKeyItem(AROMA_BUG);
        player:messageSpecial(KEYITEM_OBTAINED, AROMA_BUG);
        player:completeMission(WOTG, A_SANGUINARY_PRELUDE);
        player:addMission(WOTG, DUNGEONS_AND_DANCERS);
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;