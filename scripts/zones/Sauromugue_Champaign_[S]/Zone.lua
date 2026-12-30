-----------------------------------
--
-- Zone: Sauromugue_Champaign_[S] (98)
--
-----------------------------------
package.loaded["scripts/zones/Sauromugue_Champaign_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/zones/Sauromugue_Champaign_[S]/TextIDs");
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
        player:setPos(-104,-25.36,-410,195);
    end
    if (prevZone == 91 and player:getQuestStatus(CRYSTAL_WAR, DOWNWARD_HELIX) == QUEST_ACCEPTED and player:getVar("DownwardHelix") == 2) then
        cs = 0x0003;
    end
    -- WotG mission 42
    if (player:getCurrentMission(WOTG) == FORGET_ME_NOT and player:getVar("Wotg42Status") == 2) then
        player:completeMission(WOTG, FORGET_ME_NOT);
        player:addMission(WOTG, PILLAR_OF_HOPE);
        player:setVar("Wotg42Status", 0);
        player:setVar("Wotg42Maw", 0);
        player:delKeyItem(LARGE_MEMORY_FRAGMENT1);
        player:delKeyItem(LARGE_MEMORY_FRAGMENT2);
        player:delKeyItem(LARGE_MEMORY_FRAGMENT3);
        player:delKeyItem(LARGE_MEMORY_FRAGMENT4);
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
    if (csid == 0x0003) then
        player:setVar("DownwardHelix",3);
    end
end;