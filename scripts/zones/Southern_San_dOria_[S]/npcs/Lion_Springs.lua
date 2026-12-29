-----------------------------------
-- Area: Southern SandOria [S]
-- NPC: Door:Lion Springs
-- @zone 80
-- !pos 96 0 106
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria_[S]/TextIDs"] = nil;
-----------------------------------
require("scripts/globals/quests");
require("scripts/globals/missions");
require("scripts/globals/settings");

require("scripts/globals/keyitems");
require("scripts/zones/Southern_San_dOria_[S]/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 08
    if (player:getCurrentMission(WOTG) == IN_THE_NAME_OF_THE_FATHER and (player:getQuestStatus(CRYSTAL_WAR, FIRE_IN_THE_HOLE) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, IN_A_HAZE_OF_GLORY) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, A_FEAST_FOR_GNATS) == QUEST_COMPLETED)) then
        player:startEvent(85, player:getCampaignAllegiance(), 13, 0, 1, 3, 4, 8, 3);
        return;
    end

    -- WotG mission 16
    if (player:getCurrentMission(WOTG) == SANDSWEPT_MEMORIES) then
        player:startEvent(146, player:getCampaignAllegiance(), 0, 0, 0, 0, 0, 0, 4095);
        return;
    end

    -- WotG mission 26
    if (player:getCurrentMission(WOTG) == FATE_IN_HAZE and (player:getQuestStatus(CRYSTAL_WAR, WHAT_PRICE_LOYALTY) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, BLOOD_OF_HEROES) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, HOWL_FROM_THE_HEAVENS) == QUEST_COMPLETED)) then
        player:startEvent(151, player:getCampaignAllegiance(), 0, 1, 0);
        return;
    end

    -- WotG mission 38
    if (player:getCurrentMission(WOTG) == ADIEU__LILISETTE and (player:getQuestStatus(CRYSTAL_WAR, BONDS_OF_MYTHRIL) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, FACE_OF_THE_FUTURE) == QUEST_COMPLETED or
        player:getQuestStatus(CRYSTAL_WAR, AT_JOURNEYS_END) == QUEST_COMPLETED)) then
        player:startEvent(166, player:getCampaignAllegiance());
        return;
    end

    -- WotG mission 52
    if (player:getCurrentMission(WOTG) == WHERE_IT_ALL_BEGAN) then
        player:startEvent(175, 80, 72);
        return;
    end


    if (player:getCurrentMission(WOTG) == THE_QUEEN_OF_THE_DANCE) then
        if (player:getVar("QueenOfTheDance") == 0) then
            player:startEvent(0x0044);
        elseif (player:getVar("QueenOfTheDance") == 2) then
            player:startEvent(0x0046);
        end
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
    -- WotG mission 08
    if (csid == 85 and player:getCurrentMission(WOTG) == IN_THE_NAME_OF_THE_FATHER) then
        player:completeMission(WOTG, IN_THE_NAME_OF_THE_FATHER);
        player:addMission(WOTG, DANCERS_IN_DISTRESS);
    end

    -- WotG mission 16
    if (csid == 146 and player:getCurrentMission(WOTG) == SANDSWEPT_MEMORIES) then
        player:completeMission(WOTG, SANDSWEPT_MEMORIES);
        player:addMission(WOTG, NORTHLAND_EXPOSURE);
    end

    -- WotG mission 26
    if (csid == 151 and player:getCurrentMission(WOTG) == FATE_IN_HAZE) then
        player:setVar("Wotg26Status", 1);
        player:setPos(100.801, 1, 103.211, 31, 80);
    end

    -- WotG mission 38
    if (csid == 166 and player:getCurrentMission(WOTG) == ADIEU__LILISETTE) then
        player:completeMission(WOTG, ADIEU__LILISETTE);
        player:addMission(WOTG, BY_THE_FADING_LIGHT);
    end

    -- WotG mission 52
    if (csid == 175 and player:getCurrentMission(WOTG) == WHERE_IT_ALL_BEGAN) then
        player:addKeyItem(WEDDING_INVITATION);
        player:messageSpecial(KEYITEM_OBTAINED, WEDDING_INVITATION);
        player:completeMission(WOTG, WHERE_IT_ALL_BEGAN);
        player:addMission(WOTG, A_TOKEN_OF_TROTH);
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
    if (csid == 0x0044) then
        player:setVar("QueenOfTheDance",1);
    elseif (csid == 0x0046) then
        player:startEvent(0x0098);
    elseif (csid == 0x0098) then
        player:startEvent(0x0099);
    elseif (csid == 0x0099) then
        player:completeMission(WOTG, THE_QUEEN_OF_THE_DANCE);
        player:addMission(WOTG, WHILE_THE_CAT_IS_AWAY);
        player:delKeyItem(MAYAKOV_SHOW_TICKET);
        player:setVar("QueenOfTheDance",0);
    end
end;