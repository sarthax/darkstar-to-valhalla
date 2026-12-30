-----------------------------------
-- Area: Gustav Tunnel
-- NPC: Outcropping
-- Mission: ASA - ENEMY_OF_THE_EMPIRE_I (complete)
-- !pos -134.658 -11.366 -185.199 212
--
-- LSB ee1f794: missions/asa/05_Enemy_Of_The_Empire_I.lua CS 13
-- Empire II fight (CS 14/15) is a later batch (needs agent mobs + confrontation).
-----------------------------------
package.loaded["scripts/zones/Gustav_Tunnel/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Gustav_Tunnel/TextIDs");
require("scripts/globals/settings");
require("scripts/globals/keyitems");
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
    if (ENABLE_ASA ~= 1) then
        return;
    end

    -- Empire I: BLACK_BOOK → CS 13 → Empire II
    if (player:getCurrentMission(ASA) == ENEMY_OF_THE_EMPIRE_I and player:hasKeyItem(BLACK_BOOK)) then
        player:startEvent(13);
    end
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    if (csid == 13 and player:getCurrentMission(ASA) == ENEMY_OF_THE_EMPIRE_I) then
        -- Keep BLACK_BOOK — Empire II fight consumes it later (LSB 06_*).
        player:completeMission(ASA, ENEMY_OF_THE_EMPIRE_I);
        player:addMission(ASA, ENEMY_OF_THE_EMPIRE_II);
        player:setVar("AsaEmpireMob1", 0);
        player:setVar("AsaEmpireMob2", 0);
        player:setVar("AsaEmpireMob3", 0);
        player:setVar("AsaEmpirePlates", 0);
        player:setVar("ASA_Status", 0);
    end
end;
