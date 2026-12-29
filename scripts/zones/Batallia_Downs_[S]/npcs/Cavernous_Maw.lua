-----------------------------------
-- Area: Batallia Downs [S]
--  NPC: Cavernous Maw
-- !pos -48 0 435 84
-- Teleports Players to Batallia Downs
-----------------------------------
package.loaded["scripts/zones/Batallia_Downs_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/teleports");
require("scripts/globals/campaign");
require("scripts/zones/Batallia_Downs_[S]/TextIDs");
require("scripts/globals/titles");

require("scripts/globals/missions");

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
        player:startEvent(7, 0, 0, 0, 0, 0, 0, 3, 1);
        return;
    end
    -- WotG mission 42
    if (player:getCurrentMission(WOTG) == FORGET_ME_NOT and player:getVar("Wotg42Status") == 0) then
        player:startEvent(8, 0, 0, 0, 0, 0, 6553607, 0, 1);
        return;
    end

    if (player:getCurrentMission(WOTG) == BACK_TO_THE_BEGINNING and
        (player:getQuestStatus(CRYSTAL_WAR, CLAWS_OF_THE_GRIFFON) == QUEST_COMPLETED or
         player:getQuestStatus(CRYSTAL_WAR, THE_TIGRESS_STRIKES) == QUEST_COMPLETED or
         player:getQuestStatus(CRYSTAL_WAR, FIRES_OF_DISCONTENT) == QUEST_COMPLETED)) then
        player:startEvent(701);
    elseif (hasMawActivated(player,0) == false) then
        player:startEvent(100);
    else
        player:startEvent(101);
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
    if (csid == 7 and player:getCurrentMission(WOTG) == EDGE_OF_EXISTENCE) then
        player:completeMission(WOTG, EDGE_OF_EXISTENCE);
        player:addMission(WOTG, HER_MEMORIES);
        toMaw(player, 2);
    end
    -- WotG mission 42
    if (csid == 8 and player:getCurrentMission(WOTG) == FORGET_ME_NOT) then
        player:setVar("Wotg42Status", 1);
        player:setVar("Wotg42Maw", 2);
        player:setPos(800, 71.839, 770, 63, 89);
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
    if (csid == 100 and option == 1) then
        player:addNationTeleport(MAW,1);
        toMaw(player,2);
    elseif (csid == 101 and option == 1) then
        toMaw(player,2);
    elseif (csid == 701) then
        player:completeMission(WOTG, BACK_TO_THE_BEGINNING);
        player:addMission(WOTG, CAIT_SITH);
        player:addTitle(CAIT_SITHS_ASSISTANT);
        if (hasMawActivated(player,0) == false) then
            player:addNationTeleport(MAW,1);
        end
        toMaw(player,2);
    end

end;