-----------------------------------
-- Area: Batallia Downs
--  NPC: Cavernous Maw
-- !pos -48 0.1 435 105
-- Teleports Players to Batallia Downs [S]
-----------------------------------
package.loaded["scripts/zones/Batallia_Downs/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/teleports");
require("scripts/globals/missions");
require("scripts/globals/campaign");
require("scripts/zones/Batallia_Downs/TextIDs");
require("scripts/globals/titles");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 40
    if (player:getCurrentMission(WOTG) == EDGE_OF_EXISTENCE) then
        player:startEvent(3, 0, 0, 0, 0, 0, 0, 0, 1);
        return;
    end
    -- WotG mission 42
    if (player:getCurrentMission(WOTG) == FORGET_ME_NOT and player:getVar("Wotg42Status") == 0) then
        player:startEvent(4, 0, 1, 2964, 1700, 43, 0, 0, 0);
        return;
    end

    if (ENABLE_WOTG == 1 and player:hasKeyItem(PURE_WHITE_FEATHER) == false) then
        player:startEvent(500,0);
    elseif (ENABLE_WOTG == 1 and hasMawActivated(player,0)) then
        if (player:getCurrentMission(WOTG) == BACK_TO_THE_BEGINNING and
        (player:getQuestStatus(CRYSTAL_WAR, CLAWS_OF_THE_GRIFFON) == QUEST_COMPLETED or
         player:getQuestStatus(CRYSTAL_WAR, THE_TIGRESS_STRIKES) == QUEST_COMPLETED or
         player:getQuestStatus(CRYSTAL_WAR, FIRES_OF_DISCONTENT) == QUEST_COMPLETED)) then
        player:startEvent(501);
        else
        player:startEvent(910);
        end
    else
        player:messageSpecial(NOTHING_HAPPENS);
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
    -- WotG mission 40
    if (csid == 3 and player:getCurrentMission(WOTG) == EDGE_OF_EXISTENCE) then
        player:completeMission(WOTG, EDGE_OF_EXISTENCE);
        player:addMission(WOTG, HER_MEMORIES);
        toMaw(player, 1);
    end
    -- WotG mission 42
    if (csid == 4 and player:getCurrentMission(WOTG) == FORGET_ME_NOT) then
        player:setVar("Wotg42Status", 1);
        player:setVar("Wotg42Maw", 1);
        player:setPos(800, 71.839, 770, 63, 89);
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
    if (csid == 500) then
        local r = math.random(1,3);
        player:addKeyItem(PURE_WHITE_FEATHER);
        player:messageSpecial(KEYITEM_OBTAINED,PURE_WHITE_FEATHER);
        player:completeMission(WOTG,CAVERNOUS_MAWS);
        player:addMission(WOTG,BACK_TO_THE_BEGINNING);
        if (r == 1) then
            player:addNationTeleport(MAW,1);
            toMaw(player,1); -- go to Batallia_Downs[S]
        elseif (r == 2) then
            player:addNationTeleport(MAW,2);
            toMaw(player,3); -- go to Rolanberry_Fields_[S]
        elseif (r == 3) then
            player:addNationTeleport(MAW,4);
            toMaw(player,5); -- go to Sauromugue_Champaign_[S]
        end;
    elseif (csid == 910 and option == 1) then
        toMaw(player,1); -- go to Batallia_Downs[S]
    elseif (csid == 501) then
        player:completeMission(WOTG, BACK_TO_THE_BEGINNING);
        player:addMission(WOTG, CAIT_SITH);
        player:addTitle(CAIT_SITHS_ASSISTANT);
        toMaw(player,1);
    end;
end;