-----------------------------------
-- Area: Jugner Forest [S]
-- NPC:  Elegant Footprints
-- !pos 46.387 0.117 318.210 82
-- npc id 17114012 (sql/npc_list.sql)
-- WotG09 Dancers in Distress (LSB 09_Dancers_in_Distress)
-----------------------------------
package.loaded["scripts/zones/Jugner_Forest_[S]/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Jugner_Forest_[S]/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");

-- Quiz reward items (LSB): Lynx Meat 5667, Gold Beastcoin 748, Nyumomo Doll 1706
local quizItems = {5667, 748, 1706};

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    if (player:getCurrentMission(WOTG) == DANCERS_IN_DISTRESS and player:getVar("DancersInDistress") == 2) then
        if (player:getVar("DancersMustZone") == 1) then
            return;
        end
        local choice = player:getVar("DancersQuizOption");
        local itemId = quizItems[choice];
        if (itemId ~= nil and trade:hasItemQty(itemId, 1) and trade:getItemCount() == 1) then
            player:startEvent(3, 0, 0, 0, 0, 0, 0, 0, choice);
        end
    end
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(WOTG) == DANCERS_IN_DISTRESS) then
        local status = player:getVar("DancersInDistress");
        if (status == 1) then
            player:startEvent(2);
        elseif (status == 2) then
            -- TODO(ID needs Claude lookup): LILISETTE_IS_PREPARING TextID (LSB Jugner [S] IDs ~8417)
            -- Trade path still works with DancersQuizOption (1=Lynx Meat, 2=Gold Beastcoin, 3=Nyumomo Doll).
        end
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    if (csid == 2 and option == 19) then
        local randomChoice = math.random(1, 3);
        player:setVar("DancersQuizOption", randomChoice);
        player:updateEvent(0, 0, 0, 0, 0, 0, 0, randomChoice);
    end
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    if (csid == 2) then
        player:setVar("DancersInDistress", 2);
        player:setVar("DancersMustZone", 1);
    elseif (csid == 3) then
        player:tradeComplete();
        player:completeMission(WOTG, DANCERS_IN_DISTRESS);
        player:addMission(WOTG, DAUGHTER_OF_A_KNIGHT);
        player:setVar("DancersInDistress", 0);
        player:setVar("DancersQuizOption", 0);
        player:setVar("DancersMustZone", 0);
    end
end;
