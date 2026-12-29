-----------------------------------
--
-- Zone: Southern_San_dOria_[S] (80)
--
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");
require("scripts/globals/quests");
require("scripts/globals/missions");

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
    if (prevZone == 81) then
        if (player:getQuestStatus(CRYSTAL_WAR, KNOT_QUITE_THERE) == QUEST_ACCEPTED and player:getVar("KnotQuiteThere") == 2) then
            cs = 0x003E;
        elseif (player:getQuestStatus(CRYSTAL_WAR, DOWNWARD_HELIX) == QUEST_ACCEPTED and player:getVar("DownwardHelix") == 0) then
            cs = 0x0041;
        elseif (player:getCurrentMission(WOTG) == CAIT_SITH and
               (player:getQuestStatus(CRYSTAL_WAR, WRATH_OF_THE_GRIFFON) == QUEST_COMPLETED or
                player:getQuestStatus(CRYSTAL_WAR, A_MANIFEST_PROBLEM) == QUEST_COMPLETED or
                player:getQuestStatus(CRYSTAL_WAR, BURDEN_OF_SUSPICION) == QUEST_COMPLETED)) then
            cs = 0x0043;
        end
    end
    -- MOG HOUSE EXIT
    if ((player:getXPos() == 0) and (player:getYPos() == 0) and (player:getZPos() == 0)) then
        player:setPos(161,-2,161,94);
        if (player:getMainJob() ~= player:getVar("PlayerMainJob")) then
            cs = 0x7534;
        end
        player:setVar("PlayerMainJob",0);
    end
    -- WotG mission 15
    if (cs == -1 and player:getCurrentMission(WOTG) == CROSSROADS_OF_TIME and prevZone == 81 and (player:getQuestStatus(CRYSTAL_WAR, HONOR_UNDER_FIRE) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, BONDS_THAT_NEVER_DIE) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, THE_FORBIDDEN_PATH) == QUEST_COMPLETED)) then
        cs = 145;
    end

    -- WotG mission 26
    if (cs == -1 and player:getCurrentMission(WOTG) == FATE_IN_HAZE and player:getVar("Wotg26Status") == 1 and (player:getQuestStatus(CRYSTAL_WAR, WHAT_PRICE_LOYALTY) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, BLOOD_OF_HEROES) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, HOWL_FROM_THE_HEAVENS) == QUEST_COMPLETED)) then
        cs = 154;
    end
    -- WotG mission 26
    if (cs == -1 and player:getCurrentMission(WOTG) == FATE_IN_HAZE and player:getVar("Wotg26Status") == 2 and (player:getQuestStatus(CRYSTAL_WAR, WHAT_PRICE_LOYALTY) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, BLOOD_OF_HEROES) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, HOWL_FROM_THE_HEAVENS) == QUEST_COMPLETED)) then
        cs = 155;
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
    -- WotG mission 26
    if (csid == 154 and player:getCurrentMission(WOTG) == FATE_IN_HAZE) then
        if (option == 1) then
            player:updateEvent(player:getCampaignAllegiance(), 0, 1756);
        end
    end
    -- WotG mission 26
    if (csid == 155 and player:getCurrentMission(WOTG) == FATE_IN_HAZE) then
        if (option == 1) then
            player:updateEvent(player:getCampaignAllegiance(), 0, 1756);
        end
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- WotG mission 15
    if (csid == 145 and player:getCurrentMission(WOTG) == CROSSROADS_OF_TIME) then
        player:completeMission(WOTG, CROSSROADS_OF_TIME);
        player:addMission(WOTG, SANDSWEPT_MEMORIES);
    end

    -- WotG mission 26
    if (csid == 154 and player:getCurrentMission(WOTG) == FATE_IN_HAZE) then
        player:setVar("Wotg26Status", 2);
        player:setPos(100.801, 1, 103.211, 31, 80);
    end
    -- WotG mission 26
    if (csid == 155 and player:getCurrentMission(WOTG) == FATE_IN_HAZE) then
        player:completeMission(WOTG, FATE_IN_HAZE);
        player:addMission(WOTG, THE_SCENT_OF_BATTLE);
        player:setVar("Wotg26Status", 0);
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
    if (csid == 0x003E) then
        player:setVar("KnotQuiteThere",3);
    elseif (csid == 0x0041) then
        player:setVar("DownwardHelix",1);
    elseif (csid == 0x0043) then
        player:completeMission(WOTG, CAIT_SITH);
        player:addMission(WOTG, THE_QUEEN_OF_THE_DANCE);
    end
end;