-----------------------------------
-- Area: Beaucedine Glacier [S]
-- NPC: Regal Pawprints (17335116-17335122)
-- Ported from LandSandBoat ee1f794
-----------------------------------
require("scripts/globals/missions");

-- DSP npc id -> LSB Regal_Pawprints_N index (matched by position)
local pawprints = {
    [17335116] = 1,
    [17335117] = 2,
    [17335118] = 3,
    [17335119] = 4,
    [17335120] = 5,
    [17335121] = 6,
    [17335122] = 7,
};

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
    -- WotG mission 18
    if (player:getCurrentMission(WOTG) == TRAITOR_IN_THE_MIDST) then
        local paw = pawprints[npc:getID()];
        if (paw == 1) then
            if (player:getVar("Wotg18Status") == 31) then
                player:startEvent(14, 136, 300, 200, 100, 0, 9306117, 0, 0);
            end
        elseif (paw ~= nil and paw >= 3 and not player:getMaskBit(player:getVar("Wotg18Status"), paw - 3)) then
            player:startEvent(paw + 5);
        end
        return;
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- WotG mission 18
    if (csid >= 8 and csid <= 12 and player:getCurrentMission(WOTG) == TRAITOR_IN_THE_MIDST) then
        if (option == 1 and player:getLocalVar("Wotg18Timer") == 0) then
            player:setLocalVar("Wotg18Timer", os.time());
        elseif (option == 2) then
            player:setLocalVar("Wotg18Timer", 0);
        end
    end
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- WotG mission 18
    if (csid >= 8 and csid <= 12 and player:getCurrentMission(WOTG) == TRAITOR_IN_THE_MIDST) then
        local paw = csid - 5;
        local requiredTime = (paw <= 5) and 20 or 0;
        if (option == 1 and os.time() - player:getLocalVar("Wotg18Timer") >= requiredTime) then
            player:setMaskBit(player:getVar("Wotg18Status"), "Wotg18Status", paw - 3, true);
        end
        player:setLocalVar("Wotg18Timer", 0);
    end
    -- WotG mission 18
    if (csid == 14 and player:getCurrentMission(WOTG) == TRAITOR_IN_THE_MIDST) then
        player:completeMission(WOTG, TRAITOR_IN_THE_MIDST);
        player:addMission(WOTG, BETRAYAL_AT_BEAUCEDINE);
        player:setVar("Wotg18Status", 0);
    end
end;
