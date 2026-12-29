-----------------------------------
-- Area: Metalworks
--  NPC: Karst
-- Type: President
-- Involved in Bastok Missions 5-2
-- !pos 106 -21 0 237
-----------------------------------
package.loaded["scripts/zones/Metalworks/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/zones/Metalworks/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    local currentMission = player:getCurrentMission(BASTOK);

    if (currentMission == XARCABARD_LAND_OF_TRUTHS and player:getVar("MissionStatus") == 0) then
        player:startEvent(0x025a);
    elseif (currentMission == XARCABARD_LAND_OF_TRUTHS and player:hasKeyItem(SHADOW_FRAGMENT)) then
        player:startEvent(0x025b);
    elseif (currentMission == ON_MY_WAY) and (player:getVar("MissionStatus") == 0) then
        player:startEvent(0x02fd);
    elseif (currentMission == ON_MY_WAY) and (player:getVar("MissionStatus") == 3) then
        -- LSB 7_2_On_My_Way progressEvent(766, needsToDeliver) — letter still owed to Gumbah
        local needsToDeliver = 0;
        if (player:hasKeyItem(LETTER_FROM_WEREI) and player:getVar("[B7-2]Werei") == 0) then
            needsToDeliver = 1;
        end
        player:startEvent(0x02fe, needsToDeliver);
    else
        player:startEvent(0x0259);
    end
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
    if (csid == 0x025a) then
        player:setVar("MissionStatus",2);
    elseif (csid == 0x02fd) then
        player:setVar("MissionStatus",1);
    elseif (csid == 0x02fe or csid == 0x025b) then
        finishMissionTimeline(player, 1, csid, option);
    end
end;