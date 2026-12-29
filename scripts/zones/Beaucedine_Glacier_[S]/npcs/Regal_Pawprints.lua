-----------------------------------
-- Area: Beaucedine Glacier [S]
-- NPC: Regal Pawprints (shared name; discriminate by npc id)
-- #176: 17335116-17335122 Traitor in the Midst (M18)
-- #113: 17335117 M19 Betrayal; 17335152 M23 start; 17335153 AROMA/UMBRA bugs
-- IDs: sql/npc_list.sql
-----------------------------------
package.loaded["scripts/zones/Beaucedine_Glacier_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Beaucedine_Glacier_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");

-- DSP npc id -> LSB Regal_Pawprints_N index (matched by position) — #176 M18
local pawprints = {
    [17335116] = 1,
    [17335117] = 2,
    [17335118] = 3,
    [17335119] = 4,
    [17335120] = 5,
    [17335121] = 6,
    [17335122] = 7,
};

local PAWPRINTS_M19 = 17335117;
local PAWPRINTS_M23_START = 17335152;
local PAWPRINTS_AROMA_UMBRA = 17335153;

-----------------------------------
-- onTrade
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger
-----------------------------------

function onTrigger(player,npc)
    local npcId = npc:getID();

    -- WotG mission 18 (#176)
    if (player:getCurrentMission(WOTG) == TRAITOR_IN_THE_MIDST) then
        local paw = pawprints[npcId];
        if (paw == 1) then
            if (player:getVar("Wotg18Status") == 31) then
                player:startEvent(14, 136, 300, 200, 100, 0, 9306117, 0, 0);
            end
        elseif (paw ~= nil and paw >= 3 and not player:getMaskBit(player:getVar("Wotg18Status"), paw - 3)) then
            player:startEvent(paw + 5);
        end
        return;
    end

    -- WotG19 Betrayal at Beaucedine (#113)
    if (npcId == PAWPRINTS_M19 and player:getCurrentMission(WOTG) == BETRAYAL_AT_BEAUCEDINE) then
        local status = player:getVar("BetrayalAtBeaucedine");
        if (status == 0) then
            player:startEvent(15, 136, 300, 200, 100, 0, 9306122, 0, 0);
        elseif (status == 1) then
            local mob = GetMobByID(17334540); -- Count_Halphas
            if (mob ~= nil and mob:isSpawned() == false) then
                SpawnMob(17334540):updateClaim(player);
            end
            -- TODO(ID needs Claude lookup): UNWANTED_ATTENTION / UNUSUAL_PRESENCE TextIDs
        elseif (status == 2) then
            player:startEvent(16, 0, 300, 200, 100, 0, 0, 0, 0);
        end
        return;
    end

    -- WotG23 start (#113)
    if (npcId == PAWPRINTS_M23_START and player:getCurrentMission(WOTG) == DUNGEONS_AND_DANCERS) then
        if (player:getVar("DungeonsAndDancers") == 0) then
            player:startEvent(20, 36, 5, 1756);
        end
        return;
    end

    -- WotG23/24 bug grants (#113); M22 zone CS may already grant AROMA_BUG
    if (npcId == PAWPRINTS_AROMA_UMBRA) then
        if (player:getCurrentMission(WOTG) == DUNGEONS_AND_DANCERS
            and player:hasKeyItem(AROMA_BUG) == false) then
            player:startEvent(25, 136, 23, 1756, 0, 0, 7995412, 0, 0);
        elseif (player:getCurrentMission(WOTG) == DISTORTER_OF_TIME
            and player:hasKeyItem(UMBRA_BUG) == false) then
            player:startEvent(26, 136, 23, 1756);
        end
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- WotG mission 18 (#176)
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
    -- WotG mission 18 (#176)
    if (csid >= 8 and csid <= 12 and player:getCurrentMission(WOTG) == TRAITOR_IN_THE_MIDST) then
        local paw = csid - 5;
        local requiredTime = (paw <= 5) and 20 or 0;
        if (option == 1 and os.time() - player:getLocalVar("Wotg18Timer") >= requiredTime) then
            player:setMaskBit(player:getVar("Wotg18Status"), "Wotg18Status", paw - 3, true);
        end
        player:setLocalVar("Wotg18Timer", 0);
    elseif (csid == 14 and player:getCurrentMission(WOTG) == TRAITOR_IN_THE_MIDST) then
        player:completeMission(WOTG, TRAITOR_IN_THE_MIDST);
        player:addMission(WOTG, BETRAYAL_AT_BEAUCEDINE);
        player:setVar("Wotg18Status", 0);
    elseif (csid == 15) then
        player:setVar("BetrayalAtBeaucedine", 1);
    elseif (csid == 16) then
        player:setVar("BetrayalAtBeaucedine", 3);
        player:setPos(-15.036, -40.355, -219.202, 189, 136);
    elseif (csid == 20) then
        player:setVar("DungeonsAndDancers", 1);
    elseif (csid == 25) then
        player:addKeyItem(AROMA_BUG);
        player:messageSpecial(KEYITEM_OBTAINED, AROMA_BUG);
    elseif (csid == 26) then
        player:addKeyItem(UMBRA_BUG);
        player:messageSpecial(KEYITEM_OBTAINED, UMBRA_BUG);
    end
end;
