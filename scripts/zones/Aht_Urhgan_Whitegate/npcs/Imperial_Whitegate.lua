-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC: Imperial Whitegate
-- pos: 152, -2, 0, 50
-- Also: Transformations (BLU AF3) CS 722 — LSB ee1f794
-----------------------------------
package.loaded["scripts/zones/Aht_Urhgan_Whitegate/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/missions");
require("scripts/globals/quests");
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/titles");
require("scripts/globals/besieged");
require("scripts/zones/Aht_Urhgan_Whitegate/Shared");
require("scripts/zones/Aht_Urhgan_Whitegate/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- TRANSFORMATIONS (BLU AF3) CS 722 — checked before palace unequip gate (LSB ee1f794)
    if (player:getQuestStatus(AHT_URHGAN,TRANSFORMATIONS) == QUEST_AVAILABLE
            and player:getQuestStatus(AHT_URHGAN, OMENS) == QUEST_COMPLETED
            and player:getMainJob() == JOBS.BLU
            and player:getMainLvl() >= AF3_QUEST_LEVEL
            and player:getVar("Transformations_Prog") == 1) then
        player:startEvent(722);
    elseif (player:getEquipID(SLOT_MAIN) == 0 and player:getEquipID(SLOT_SUB) == 0 and
            player:getEquipID(SLOT_RANGE) == 0 and player:getEquipID(SLOT_AMMO) == 0) then
        if (player:getCurrentMission(TOAU) == GUESTS_OF_THE_EMPIRE and player:getVar("AhtUrganStatus") == 1 and
                doRoyalPalaceArmorCheck(player) == true) then
            player:startEvent(3078,0,1,0,0,0,0,0,1,0);
        elseif (player:getCurrentMission(TOAU) == SEAL_OF_THE_SERPENT) then
            player:startEvent(3111);
        elseif (player:getCurrentMission(TOAU) == IMPERIAL_CORONATION and
                doRoyalPalaceArmorCheck(player) == true) then
            player:startEvent(3140,getMercenaryRank(player),player:getTitle(),0,0,0,0,0,0,0);
        elseif (player:getCurrentMission(TOAU) >= IMPERIAL_CORONATION and
                doRoyalPalaceArmorCheck(player) == true) then
            local ring = player:getVar("TOAU_RINGTIME");
            local standard = player:hasItem(129);

            local ringParam = 0;

            if (ring == 0) then
                ringParam = 1;
            end

            local standardParam = 0;

            if (standard == false) then
                standardParam = 1;
            end

            if (ringParam > 0 or standardParam > 0) then
                player:startEvent(3155,standardParam,ringParam,0,0,0,0,0,0,0);
            end
        end
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    printf("Update CSID: %u",csid);
    printf("Update RESULT: %u",option);

    if(csid == 3140 or csid == 3155) then
        if (option == 1) then
            player:setVar("TOAU_RINGTIME", os.time());
            player:addItem(15807);
        elseif (option == 2) then
            player:setVar("TOAU_RINGTIME", os.time());
            player:addItem(15808);
        elseif (option == 3) then
            player:setVar("TOAU_RINGTIME", os.time());
            player:addItem(15809);
        elseif (option == 4) then
            player:addItem(129);
        elseif (option == 99) then
            player:updateEvent(15807,15808,15809);
        end
    end
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    printf("Finish CSID: %u",csid);
    printf("Finish RESULT: %u",option);

    -- TRANSFORMATIONS CS 722 — anchored above the mission finish chain so this hunk
    -- does not touch the csid==3155 arm (upstream sarthax #191 @ 8e77fed9b3).
    if (csid == 722) then
        player:addQuest(AHT_URHGAN,TRANSFORMATIONS);
        player:setVar("BluAF_Remaining",7); -- LSB [BLUAF]Remaining — craft window
        player:setVar("Transformations_Prog",1); -- keep Prog for Alzadaal regions (LSB Prog stays through begin)
        return;
    end

    if (csid == 3078) then
        player:completeMission(TOAU,GUESTS_OF_THE_EMPIRE);
        player:setVar("AhtUrganStatus",0);
        player:addTitle(OVJANGS_ERRAND_RUNNER);
        player:addItem(2186) -- Imperial Mythril Piece Reward
        player:needToZone(true);
        player:setVar("TOAUM18_STARTDAY", VanadielDayOfTheYear());
        player:addMission(TOAU,PASSING_GLORY);
    elseif (csid == 3111) then
        player:completeMission(TOAU,SEAL_OF_THE_SERPENT);
        player:addMission(TOAU,MISPLACED_NOBILITY);
    elseif (csid == 3140) then
        player:completeMission(TOAU,IMPERIAL_CORONATION);
        player:addMission(TOAU,THE_EMPRESS_CROWNED);
    elseif (csid == 3155 and option == 6) then
        player:addItem(129);
    end
end;

