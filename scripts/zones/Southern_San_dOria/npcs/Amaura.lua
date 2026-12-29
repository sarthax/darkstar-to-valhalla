-----------------------------------
-- Area: Southern San d'Oria
-- NPC:  Amaura
-- Involved in Quest: The Medicine Woman, To Cure a Cough
-- @zone 230
-- !pos -85 -6 89
-----------------------------------
package.loaded["scripts/zones/Southern_San_dOria/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/titles");
require("scripts/globals/keyitems");
require("scripts/globals/quests");
require("scripts/zones/Southern_San_dOria/TextIDs");

require("scripts/globals/missions");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 1 and trade:hasItemQty(2728, 1) and trade:getItemCount() == 1) then
        player:startEvent(937, 0, 2);
        return;
    end


    if (player:hasKeyItem(AMAURAS_FORMULA) == true) then
        if (trade:hasItemQty(920,1) == true and trade:hasItemQty(642,1) == true and trade:hasItemQty(846,1) == true and trade:getItemCount() == 3) then
            player:startEvent(0x027D);
        end
    end

end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 0 and (player:getQuestStatus(SANDORIA, THE_MEDICINE_WOMAN) ~= QUEST_ACCEPTED and player:getVar("DiaryPage") ~= 3 and player:getQuestStatus(SANDORIA, TO_CURE_A_COUGH) ~= QUEST_ACCEPTED)) then
        player:startEvent(935, 0, 2);
        return;
    end
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 1 and player:getVar("Wotg10Option") == 0 and (player:getQuestStatus(SANDORIA, THE_MEDICINE_WOMAN) ~= QUEST_ACCEPTED and player:getVar("DiaryPage") ~= 3 and player:getQuestStatus(SANDORIA, TO_CURE_A_COUGH) ~= QUEST_ACCEPTED)) then
        player:startEvent(936);
        return;
    end
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 3 and player:getLocalVar("Wotg10Seen938") == 0 and (player:getQuestStatus(SANDORIA, THE_MEDICINE_WOMAN) ~= QUEST_ACCEPTED and player:getVar("DiaryPage") ~= 3 and player:getQuestStatus(SANDORIA, TO_CURE_A_COUGH) ~= QUEST_ACCEPTED)) then
        player:setLocalVar("Wotg10Seen938", 1);
        player:startEvent(938);
        return;
    end
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 5 and (player:getQuestStatus(SANDORIA, THE_MEDICINE_WOMAN) ~= QUEST_ACCEPTED and player:getVar("DiaryPage") ~= 3 and player:getQuestStatus(SANDORIA, TO_CURE_A_COUGH) ~= QUEST_ACCEPTED)) then
        player:startEvent(939, 0, 0, 0, 31, 0, 0, 1);
        return;
    end
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 6 and player:getLocalVar("Wotg10MustZone") == 0 and player:getVar("Wotg10Timer") <= (VanadielYear() * 360 + VanadielDayOfTheYear()) and (player:getQuestStatus(SANDORIA, THE_MEDICINE_WOMAN) ~= QUEST_ACCEPTED and player:getVar("DiaryPage") ~= 3 and player:getQuestStatus(SANDORIA, TO_CURE_A_COUGH) ~= QUEST_ACCEPTED)) then
        player:startEvent(941);
        return;
    end
    -- WotG mission 10
    if (player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT and player:getVar("Wotg10Status") == 6 and player:getLocalVar("Wotg10Seen") == 0 and (player:getQuestStatus(SANDORIA, THE_MEDICINE_WOMAN) ~= QUEST_ACCEPTED and player:getVar("DiaryPage") ~= 3 and player:getQuestStatus(SANDORIA, TO_CURE_A_COUGH) ~= QUEST_ACCEPTED)) then
        player:startEvent(940);
        return;
    end


    medicineWoman = player:getQuestStatus(SANDORIA,THE_MEDICINE_WOMAN);
    toCureaCough = player:getQuestStatus(SANDORIA,TO_CURE_A_COUGH);

    if (medicineWoman == QUEST_ACCEPTED) then
        amaurasFormulaKI = player:hasKeyItem(AMAURAS_FORMULA);
        coldMedicine = player:hasKeyItem(COLD_MEDICINE);

        if (amaurasFormulaKI == false and coldMedicine == false) then
            player:startEvent(0x027C);
        else
            player:startEvent(0x0282);
        end
    elseif (player:getVar("DiaryPage") == 3 or toCureaCough == QUEST_ACCEPTED) then
        if (player:hasKeyItem(THYME_MOSS) == false and player:hasKeyItem(COUGH_MEDICINE) == false) then
            player:startEvent(0x0285); -- need thyme moss for cough med
        elseif (player:hasKeyItem(THYME_MOSS) == true) then
            player:startEvent(0x0286); -- receive cough med for Nenne
        end
    else
        player:startEvent(0x0282);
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
    -- WotG mission 10
    if (csid == 935 and player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT) then
        player:setVar("Wotg10Status", 1);
    end
    -- WotG mission 10
    if (csid == 936 and player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT) then
        player:setVar("Wotg10Option", 1);
    end
    -- WotG mission 10
    if (csid == 937 and player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT) then
        -- The player keeps the Cernunnos Bulb.
        player:setVar("Wotg10Status", 2);
    end
    -- WotG mission 10
    if (csid == 939 and player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT) then
        player:delKeyItem(CERNUNNOS_RESIN);
        player:setVar("Wotg10Status", 6);
        player:setVar("Wotg10Timer", (VanadielYear() * 360 + VanadielDayOfTheYear()) + 1);
        player:setLocalVar("Wotg10MustZone", 1);
    end
    -- WotG mission 10
    if (csid == 940 and player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT) then
        player:setLocalVar("Wotg10Seen", 1);
        player:setLocalVar("Wotg10MustZone", 1);
    end
    -- WotG mission 10
    if (csid == 941 and player:getCurrentMission(WOTG) == DAUGHTER_OF_A_KNIGHT) then
        player:addKeyItem(BOTTLE_OF_TREANT_TONIC);
        player:messageSpecial(KEYITEM_OBTAINED, BOTTLE_OF_TREANT_TONIC);
        player:completeMission(WOTG, DAUGHTER_OF_A_KNIGHT);
        player:addMission(WOTG, A_SPOONFUL_OF_SUGAR);
        player:setVar("Wotg10Status", 0);
        player:setVar("Wotg10Option", 0);
        player:setVar("Wotg10Timer", 0);
    end

    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);

    if (csid == 0x027C and option == 0) then
        player:addKeyItem(AMAURAS_FORMULA);
        player:messageSpecial(KEYITEM_OBTAINED,AMAURAS_FORMULA);
    elseif (csid == 0x027D) then
        player:tradeComplete();
        player:delKeyItem(AMAURAS_FORMULA);
        player:addKeyItem(COLD_MEDICINE);
        player:messageSpecial(KEYITEM_OBTAINED,COLD_MEDICINE);
    elseif (csid == 0x0285) then
        player:addQuest(SANDORIA,TO_CURE_A_COUGH);
    elseif (csid == 0x0286) then
        player:delKeyItem(THYME_MOSS);
        player:addKeyItem(COUGH_MEDICINE);
        player:messageSpecial(KEYITEM_OBTAINED,COUGH_MEDICINE);
    end

end;