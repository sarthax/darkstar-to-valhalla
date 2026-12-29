-----------------------------------
-- Area: Inner Horutoto Ruins
-- NPC:  _5cb (Gate of Darkness)
-- !pos -228 0 99 192
-----------------------------------
package.loaded["scripts/zones/Inner_Horutoto_Ruins/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Inner_Horutoto_Ruins/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WINDURST) == THE_JESTER_WHO_D_BE_KING and player:getVar("MissionStatus") == 9) then
        player:startEvent(0x004B);
    else
        player:messageSpecial(DOOR_FIRMLY_CLOSED);
    end
    return 1;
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
    if (csid == 0x004B) then
        -- LSB CS 75: clear Book of the Gods mid-mission
        player:setVar("MissionStatus",10);
        if (player:hasKeyItem(BOOK_OF_THE_GODS)) then
            player:delKeyItem(BOOK_OF_THE_GODS);
        end
    end
end;