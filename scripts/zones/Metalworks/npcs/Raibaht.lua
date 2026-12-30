-----------------------------------
-- Area: Metalworks
-- NPC:  Raibaht
-- Starts and Finishes Quest: Dark Legacy, Teak Me to the Stars
-- Involved in Quest: The Usual, Riding on the Clouds
-- !pos -26.263 -10.000 -3.596 237
-----------------------------------
package.loaded["scripts/zones/Metalworks/TextIDs"] = nil;
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/globals/quests");
require("scripts/zones/Metalworks/TextIDs");

local GARHADA_TEAK_LUMBER = 1727;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)

    -- Teak Me to the Stars (LSB ee1f794 bastok/Teak_Me_to_the_Stars.lua)
    if (player:getQuestStatus(BASTOK, TEAK_ME_TO_THE_STARS) == QUEST_ACCEPTED) then
        if (trade:hasItemQty(GARHADA_TEAK_LUMBER, 1) and trade:getItemCount() == 1) then
            player:startEvent(865);
            return;
        end
    end

    if (player:getQuestStatus(JEUNO,RIDING_ON_THE_CLOUDS) == QUEST_ACCEPTED and player:getVar("ridingOnTheClouds_2") == 7) then
        if (trade:hasItemQty(1127,1) and trade:getItemCount() == 1) then -- Trade Kindred seal
            player:setVar("ridingOnTheClouds_2",0);
            player:tradeComplete();
            player:addKeyItem(SMILING_STONE);
            player:messageSpecial(KEYITEM_OBTAINED,SMILING_STONE);
        end
    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local darkLegacy = player:getQuestStatus(BASTOK,DARK_LEGACY);
    local teakMe = player:getQuestStatus(BASTOK, TEAK_ME_TO_THE_STARS);
    local mLvl = player:getMainLvl();
    local mJob = player:getMainJob();

    local WildcatBastok = player:getVar("WildcatBastok");

    if (player:getQuestStatus(BASTOK,LURE_OF_THE_WILDCAT_BASTOK) == QUEST_ACCEPTED and player:getMaskBit(WildcatBastok,5) == false) then
        player:startEvent(0x03a5);
    elseif (darkLegacy == QUEST_AVAILABLE and mJob == 8 and mLvl >= AF1_QUEST_LEVEL) then
        player:startEvent(0x02ef); -- Start Quest "Dark Legacy"
    elseif (player:hasKeyItem(DARKSTEEL_FORMULA)) then
        player:startEvent(0x02f3); -- Finish Quest "Dark Legacy"
    elseif (player:hasKeyItem(127) and player:getVar("TheUsual_Event") ~= 1) then
        player:startEvent(0x01fe);
    elseif (teakMe == QUEST_AVAILABLE and player:getFameLevel(BASTOK) >= 3) then
        -- LSB: param7 = 2 after CoP Call of the Wyrmking for extra dialog
        local wyrmkingParam = 0;
        if (player:hasCompletedMission(COP, THE_CALL_OF_THE_WYRMKING)) then
            wyrmkingParam = 2;
        end
        player:startEvent(864, 0, GARHADA_TEAK_LUMBER, 0, 0, 0, 0, wyrmkingParam);
    elseif (teakMe == QUEST_ACCEPTED) then
        player:startEvent(871, 0, GARHADA_TEAK_LUMBER);
    else
        player:startEvent(0x01f5);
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

    if (csid == 0x01fe and option == 0) then
        player:setVar("TheUsual_Event",1);
    elseif (csid == 0x02ef) then
        player:addQuest(BASTOK,DARK_LEGACY);
        player:setVar("darkLegacyCS",1);
    elseif (csid == 0x02f3) then
        if (player:getFreeSlotsCount() == 0) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,16798); -- Raven Scythe
        else
            player:delKeyItem(DARKSTEEL_FORMULA);
            player:addItem(16798);
            player:messageSpecial(ITEM_OBTAINED, 16798); -- Raven Scythe
            player:setVar("darkLegacyCS",0);
            player:addFame(BASTOK,AF1_FAME);
            player:completeQuest(BASTOK,DARK_LEGACY);
        end
    elseif (csid == 0x03a5) then
        player:setMaskBit(player:getVar("WildcatBastok"),"WildcatBastok",5,true);
    elseif (csid == 864) then
        player:addQuest(BASTOK, TEAK_ME_TO_THE_STARS);
    elseif (csid == 865) then
        if (player:getQuestStatus(BASTOK, TEAK_ME_TO_THE_STARS) == QUEST_ACCEPTED) then
            player:tradeComplete();
            player:addGil(GIL_RATE * 2100);
            player:messageSpecial(GIL_OBTAINED, GIL_RATE * 2100);
            player:addFame(BASTOK, 30);
            player:completeQuest(BASTOK, TEAK_ME_TO_THE_STARS);
            -- LSB also setMustZone(HYPER_ACTIVE); Hyper Active not ported yet — deferred.
        end
    end

end;
