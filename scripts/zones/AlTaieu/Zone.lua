-----------------------------------
--
-- Zone: AlTaieu (33)
--
-----------------------------------
package.loaded["scripts/zones/AlTaieu/TextIDs"] = nil;
-----------------------------------

require("scripts/globals/settings");
require("scripts/zones/AlTaieu/TextIDs");
require("scripts/globals/titles");
require("scripts/globals/keyitems");
require("scripts/globals/missions");

-----------------------------------
-- onInitialize
-----------------------------------

function onInitialize(zone)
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
-- onZoneIn        
----------------------------------- 

function onZoneIn(player,prevZone)        
    local cs = -1;    
    if ((player:getXPos() == 0) and (player:getYPos() == 0) and (player:getZPos() == 0)) then    
        player:setPos(-25,-1 ,-620 ,33);
    end    
    if (player:getCurrentMission(COP) == GARDEN_OF_ANTIQUITY and player:getVar("PromathiaStatus")==0) then
       cs=0x0001;
    elseif (player:getCurrentMission(COP) == WHEN_ANGELS_FALL and player:getVar("PromathiaStatus")==6) then
       -- LSB 8_3_When_Angels_Fall: Al'Taieu CS 165 completes mission
       cs=0x00A5;
    elseif (player:getCurrentMission(COP) == DAWN and player:getVar("PromathiaStatus")==0) then  
      cs=0x00A7;
    end
    return cs;    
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
    --printf("CSID: %u",csid);
    --printf("RESULT: %u",option);
end;    

----------------------------------- 
-- onEventFinish    
----------------------------------- 

function onEventFinish(player,csid,option)    
    --printf("CSID: %u",csid);
    --printf("RESULT: %u",option);
    if (csid == 0x0001) then
        player:setVar("PromathiaStatus",1);
        player:addKeyItem(LIGHT_OF_ALTAIEU);
        player:messageSpecial(KEYITEM_OBTAINED,LIGHT_OF_ALTAIEU);
        player:addTitle(SEEKER_OF_THE_LIGHT);    
    elseif (csid == 0x00A5) then
        -- TODO(ID needs Claude lookup): MYSTERIOUS_AMULET_PRISHE + RETURN_AMULET_TO_PRISHE TextID
        -- DSP keyitems.lua has no distinct Prishe-amulet constant; Garden zone-in also omits the grant.
        player:setVar("PromathiaStatus",0);
        player:completeMission(COP,WHEN_ANGELS_FALL);
        player:addMission(COP,DAWN);
    elseif (csid == 0x00A7) then        
        player:setVar("PromathiaStatus",1);
    end
end;    
