-----------------------------------
-- Area: Norg
-- NPC:  Ryoma
-- Start and Finish Quest: 20 in Pirate Years, I'll Take the Big Box, True Will
-- Involved in Quest: Ayame and Kaede
-- Starts and Finishes: Bugi Soden (Blade: Ku)
-- !pos -23 0 -9 252
-- WS events 184-189 from LSB ee1f794 Bugi_Soden.lua
-----------------------------------
package.loaded["scripts/zones/Norg/TextIDs"] = nil;
-----------------------------------
require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/shop");
require("scripts/globals/quests");
require("scripts/globals/status");
require("scripts/globals/ws_quest");
require("scripts/zones/Norg/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getQuestStatus(OUTLANDS,BUGI_SODEN) == QUEST_ACCEPTED
        and player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH) == false) then
        wsQuest.onTrialWeaponTrade(player, trade, wsQuest.ITEM_KODACHI_OF_TRIALS, 186, 187);
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

    local bugiStatus = player:getQuestStatus(OUTLANDS, BUGI_SODEN);

    -- Bugi Soden (Blade: Ku) -- events from LSB ee1f794
    if (bugiStatus == QUEST_ACCEPTED) then
        if (player:hasKeyItem(ANNALS_OF_TRUTH)) then
            player:startEvent(189); -- complete
        elseif (player:hasKeyItem(MAP_TO_THE_ANNALS_OF_TRUTH)) then
            player:startEvent(188); -- cont 2
        else
            player:startEvent(185); -- cont 1
        end
        return;
    elseif (bugiStatus == QUEST_AVAILABLE
        and wsQuest.canStart(player, SKILL_KAT, wsQuest.ITEM_KODACHI_OF_TRIALS, 250)) then
        player:startEvent(184); -- start
        return;
    end

    local twentyInPirateYears = player:getQuestStatus(OUTLANDS,TWENTY_IN_PIRATE_YEARS);
    local illTakeTheBigBox = player:getQuestStatus(OUTLANDS,I_LL_TAKE_THE_BIG_BOX);
    local trueWill = player:getQuestStatus(OUTLANDS,TRUE_WILL);

    local mLvl = player:getMainLvl();
    local mJob = player:getMainJob();

    if (player:getQuestStatus(BASTOK,AYAME_AND_KAEDE) == QUEST_ACCEPTED) then
        if (player:getVar("AyameAndKaede_Event") == 3) then
            player:startEvent(0x005f); -- During Quest "Ayame and Kaede"
        else
            player:startEvent(0x005e);
        end
    elseif (twentyInPirateYears == QUEST_AVAILABLE and mJob == 13 and mLvl >= 40) then
        player:startEvent(0x0085); -- Start Quest "20 in Pirate Years"
    elseif (twentyInPirateYears == QUEST_ACCEPTED and player:hasKeyItem(TRICK_BOX)) then
        player:startEvent(0x0086); -- Finish Quest "20 in Pirate Years"
    elseif (twentyInPirateYears == QUEST_COMPLETED and illTakeTheBigBox == QUEST_AVAILABLE and mJob == 13 and mLvl >= 50 and player:needToZone() == false) then
        player:startEvent(0x0087); -- Start Quest "I'll Take the Big Box"
    elseif (illTakeTheBigBox == QUEST_COMPLETED and trueWill == QUEST_AVAILABLE and mJob == 13) then
        player:startEvent(0x0088); -- Start Quest "True Will"
    elseif (player:hasKeyItem(OLD_TRICK_BOX) and player:getVar("trueWillCS") == 0) then
        player:startEvent(0x0089);
    elseif (player:getVar("trueWillCS") == 1) then
        player:startEvent(0x008a);
    else
        player:startEvent(0x005e);
    end

end;

--0x00af  0x005e  0x005f  0x0085  0x0086  0x0087  0x0088  0x0089  0x008a  0x00b8  0x00b9  0x00ba  0x00bb  0x00bc  0x00bd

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

    if (csid == 184) then
        wsQuest.begin(player, OUTLANDS, BUGI_SODEN, wsQuest.ITEM_KODACHI_OF_TRIALS, option, true);
    elseif (csid == 185) then
        wsQuest.onContEvent(player, OUTLANDS, BUGI_SODEN, wsQuest.ITEM_KODACHI_OF_TRIALS, option, 2);
    elseif (csid == 187) then
        wsQuest.onFinishedWeapon(player);
    elseif (csid == 189) then
        wsQuest.complete(player, OUTLANDS, BUGI_SODEN, wsQuest.UNLOCK_BLADE_KU, NORG, 20, BLADE_KU_LEARNED);
    elseif (csid == 0x005f) then
        player:addKeyItem(SEALED_DAGGER);
        player:messageSpecial(KEYITEM_OBTAINED, SEALED_DAGGER);
        player:delKeyItem(STRANGELY_SHAPED_CORAL);
        player:setVar("AyameAndKaede_Event", 4);
    elseif (csid == 0x0085) then
        player:addQuest(OUTLANDS,TWENTY_IN_PIRATE_YEARS);
        player:setVar("twentyInPirateYearsCS",1);
    elseif (csid == 0x0086) then
        if (player:getFreeSlotsCount() <= 1) then
            player:messageSpecial(ITEM_CANNOT_BE_OBTAINED,17771);
        else
            player:delKeyItem(TRICK_BOX);
            player:addItem(17771);
            player:addItem(17772);
            player:messageSpecial(ITEM_OBTAINED, 17771); -- Anju
            player:messageSpecial(ITEM_OBTAINED, 17772); -- Zushio
            player:needToZone();
            player:setVar("twentyInPirateYearsCS",0);
            player:addFame(NORG,30);
            player:completeQuest(OUTLANDS,TWENTY_IN_PIRATE_YEARS);
        end
    elseif (csid == 0x0087) then
        player:addQuest(OUTLANDS,I_LL_TAKE_THE_BIG_BOX);
    elseif (csid == 0x0088) then
        player:addQuest(OUTLANDS,TRUE_WILL);
    elseif (csid == 0x0089) then
        player:setVar("trueWillCS",1);
    end

end;
