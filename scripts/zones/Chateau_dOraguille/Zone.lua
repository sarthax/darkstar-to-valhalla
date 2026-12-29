-----------------------------------
--
-- Zone: Chateau_dOraguille (233)
--
-----------------------------------
package.loaded["scripts/zones/Chateau_dOraguille/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/zones/Chateau_dOraguille/TextIDs");

-----------------------------------
-- onInitialize
-----------------------------------

function onInitialize(zone)
end;        

-----------------------------------        
-- onZoneIn        
-----------------------------------        

function onZoneIn(player,prevZone)        
    
    local currentMission = player:getCurrentMission(SANDORIA);
    local MissionStatus = player:getVar("MissionStatus");
    local cs = -1;
    
    if ((player:getXPos() == 0) and (player:getYPos() == 0) and (player:getZPos() == 0)) then    
        player:setPos(14.872,8.918,24.002,255);
    end
    
    if (prevZone == 231 and currentMission == THE_CRYSTAL_SPRING and player:getVar("MissionStatus") == 2) then    
        cs = 0x022b;
    elseif (currentMission == THE_HEIR_TO_THE_LIGHT and MissionStatus == 1) then
        cs = 0x000a;
    elseif (prevZone == 231 and player:hasKeyItem(MESSAGE_TO_JEUNO_SANDORIA)) then
        cs = 0x01FD;
    elseif (player:getVar("SecretWeaponStatus") == 1) then
        cs = 0x0000;
    elseif (currentMission == COMING_OF_AGE and MissionStatus == 0) then
        cs = 0x0074;
    elseif (player:getCurrentMission(TOAU) == CONFESSIONS_OF_ROYALTY
        and player:getVar("ToauConfessionsForceIn") == 1) then
        -- LSB 05_Confessions_of_Royalty: forced Chateau CS 563 for low-rank players
        cs = 563;
    end
    
    return cs;
    
end;        

-----------------------------------        
-- onConquestUpdate        
-----------------------------------        

function onConquestUpdate(zone, updatetype)
    local players = zone:getPlayers();
    
    for name, player in pairs(players) do
        conquestUpdate(zone, player, updatetype, CONQUEST_BASE);
    end
end;

-----------------------------------    
-- onRegionEnter    
-----------------------------------    

function onRegionEnter(player,region)    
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
    
    if (csid == 0x022b) then    
        player:setVar("MissionStatus",3);
    elseif (csid == 0x01FD) then
        player:setVar("MissionStatus",9);
        player:delKeyItem(MESSAGE_TO_JEUNO_SANDORIA);
    elseif (csid == 0) then
        player:setVar("SecretWeaponStatus",2)
    elseif (csid == 0x000a) then
        player:setVar("MissionStatus",2)
    elseif (csid == 0x0074) then
        player:setVar("MissionStatus",1)
    elseif (csid == 563) then
        player:setVar("ToauConfessionsForceIn", 0);
        player:delKeyItem(RAILLEFALS_LETTER);
        player:completeMission(TOAU, CONFESSIONS_OF_ROYALTY);
        player:addMission(TOAU, EASTERLY_WINDS);
        -- Eject players who lack normal Chateau access (LSB setPos to Northern San d'Oria)
        player:setPos(0, 0, 100, 64, 231);
    end
    
end;        
