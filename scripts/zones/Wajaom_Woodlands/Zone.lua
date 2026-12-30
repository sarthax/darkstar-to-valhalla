-----------------------------------
--
-- Zone: Wajaom_Woodlands (51)
--
-----------------------------------
package.loaded["scripts/zones/Wajaom_Woodlands/TextIDs"] = nil;
package.loaded["scripts/globals/chocobo_digging"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/missions");
require("scripts/globals/quests");
require("scripts/globals/titles");
require("scripts/globals/keyitems");
require("scripts/globals/common");
require("scripts/zones/Wajaom_Woodlands/TextIDs");
require("scripts/globals/chocobo_digging");

-----------------------------------
-- Chocobo Digging vars
-----------------------------------
local itemMap = {
                    -- itemid, abundance, requirement
                    { 770, 50, DIGREQ_NONE },
                    { 2150, 60, DIGREQ_NONE },
                    { 622, 197, DIGREQ_NONE },
                    { 2155, 23, DIGREQ_NONE },
                    { 739, 5, DIGREQ_NONE },
                    { 17296, 133, DIGREQ_NONE },
                    { 703, 69, DIGREQ_NONE },
                    { 2213, 135, DIGREQ_NONE },
                    { 838, 21, DIGREQ_NONE },
                    { 4096, 100, DIGREQ_NONE },  -- all crystals
                    { 1255, 10, DIGREQ_NONE }, -- all ores
                    { 688, 144, DIGREQ_BURROW },
                    { 702, 14, DIGREQ_BURROW },
                    { 690, 23, DIGREQ_BURROW },
                    { 1446, 3, DIGREQ_BURROW },
                    { 700, 14, DIGREQ_BURROW },
                    { 699, 37, DIGREQ_BURROW },
                    { 701, 28, DIGREQ_BURROW },
                    { 696, 23, DIGREQ_BURROW },
                    { 678, 9, DIGREQ_BORE },
                    { 645, 3, DIGREQ_BORE },
                    { 768, 193, DIGREQ_BORE },
                    { 737, 22, DIGREQ_BORE },
                    { 2475, 3, DIGREQ_BORE },
                    { 738, 3, DIGREQ_BORE },
                    { 4570, 10, DIGREQ_MODIFIER },
                    { 4487, 11, DIGREQ_MODIFIER },
                    { 4409, 12, DIGREQ_MODIFIER },
                    { 1188, 10, DIGREQ_MODIFIER },
                    { 4532, 12, DIGREQ_MODIFIER },
                };

local messageArray = { DIG_THROW_AWAY, FIND_NOTHING, ITEM_OBTAINED };

-----------------------------------
-- onChocoboDig
-----------------------------------
function onChocoboDig(player, precheck)
    return chocoboDig(player, itemMap, precheck, messageArray);
end;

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
    local embersStatus = player:getQuestStatus(AHT_URHGAN, EMBERS_OF_HIS_PAST);
    local embersProg = player:getVar("EmbersPast_Prog");
    -- LSB Unraveling Reason: CS 11 at status 1 (Pherimociel warps to real coords, not 0,0,0)
    -- Keep upstream #223 handling; do not force setPos(-200,...) on 0,0,0 entry.
    if (player:getCurrentMission(TOAU) == UNRAVELING_REASON and player:getVar("AhtUrganStatus") == 1) then
        cs = 11;
    -- Embers of His Past Wajaom CS chain (LSB ee1f794) — before 0,0,0 default
    elseif (embersStatus == QUEST_ACCEPTED and embersProg == 1) then
        cs = 16;
    elseif (embersStatus == QUEST_ACCEPTED and embersProg == 2) then
        cs = 17;
    elseif (embersStatus == QUEST_ACCEPTED and embersProg == 6) then
        cs = 18;
    elseif (embersStatus == QUEST_ACCEPTED and embersProg == 7) then
        cs = 19;
    -- Saga of the Skyserpent warp from Fari-Wari CS 953 (LSB ee1f794)
    elseif (player:getQuestStatus(AHT_URHGAN, SAGA_OF_THE_SKYSERPENT) == QUEST_ACCEPTED
        and player:getVar("SagaSkyserpent_Prog") == 1) then
        cs = 12;
    elseif (player:getXPos() == 0 and player:getYPos() == 0 and player:getZPos() == 0) then
        player:setPos(610.542,-28.547,356.247,122);
    elseif (player:getVar("threemenandaclosetCS") == 2 and prevZone == 50) then
        cs = 0x01fe;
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
    -- printf("Update CSID: %u",csid);
    -- printf("Update RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("Finish CSID: %u",csid);
    -- printf("Finish RESULT: %u",option);
    if (csid == 0x01fe) then
        player:setVar("threemenandaclosetCS",3);
    elseif (csid == 11) then
        player:startEvent(21);
    elseif (csid == 21) then
        player:startEvent(22);
    elseif (csid == 22) then
        player:completeMission(TOAU,UNRAVELING_REASON);
        player:setTitle(ENDYMION_PARATROOPER);
        player:setVar("TOAUM40_STARTDAY", 0);
        player:setVar("AhtUrganStatus", 0);
        player:addMission(TOAU,LIGHT_OF_JUDGMENT);
    elseif (csid == 12) then
        -- Saga of the Skyserpent: chain CS 13
        player:startEvent(13);
    elseif (csid == 13) then
        player:setVar("SagaSkyserpent_Prog", 2);
        player:setVar("SagaSkyserpent_Stage", vanaDay());
        player:delKeyItem(LILAC_RIBBON);
        player:setPos(80, -6, -123, 65, 50); -- Aht Urhgan Whitegate
    -- Embers of His Past (LSB ee1f794 Embers_of_His_Past.lua)
    elseif (csid == 16) then
        player:setVar("EmbersPast_Prog", 2);
        player:setPos(0, 0, 0, 0, 51); -- re-enter for CS 17
    elseif (csid == 17) then
        player:setVar("EmbersPast_Prog", 3);
        player:setPos(80, -6, -123, 55, 50); -- Whitegate
    elseif (csid == 18) then
        player:setVar("EmbersPast_Prog", 7);
        player:setPos(0, 0, 0, 0, 51); -- re-enter for CS 19
    elseif (csid == 19) then
        local HYDRANGEA = 2729; -- sql/item_basic.sql
        player:messageSpecial(ITEM_RETURNED, HYDRANGEA);
        player:setVar("EmbersPast_Prog", 8);
        player:setPos(80, -6, -123, 55, 50); -- Whitegate (no timer; AGENTS)
    end
end;
