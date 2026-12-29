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
    -- LSB 7_5: Warrior's Path Status 3 → CS 1 completes → Garden of Antiquity
    if (player:getCurrentMission(COP) == THE_WARRIOR_S_PATH and player:getVar("PromathiaStatus")==3) then
       cs=0x0001;
    elseif (player:getCurrentMission(COP) == GARDEN_OF_ANTIQUITY and player:getVar("PromathiaStatus")==0) then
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
        if (player:getCurrentMission(COP) == THE_WARRIOR_S_PATH) then
            -- Additive LSB 7_5 path (Status 3 after CS 34); Valhalla usually completes in BCNM
            -- Race light steal: Hume→Vahzl, Elvaan→Mea, Taru→Holla, Mithra→Dem, Galka→Altaieu
            local race = player:getRace();
            local raceId = (race <= 7) and math.ceil(race / 2) or 5;
            local stolenLights = {
                [1] = LIGHT_OF_VAHZL,
                [2] = LIGHT_OF_MEA,
                [3] = LIGHT_OF_HOLLA,
                [4] = LIGHT_OF_DEM,
                [5] = LIGHT_OF_ALTAIEU,
            };
            local stolenLight = stolenLights[raceId];
            if (player:hasKeyItem(MYSTERIOUS_AMULET_DRAINED)) then
                player:delKeyItem(MYSTERIOUS_AMULET_DRAINED);
            end
            -- TODO(ID needs Claude lookup): AMULET_SHATTERED / LIGHT_STOLEN / OBTAIN_BUT_STOLEN TextIDs (LSB AlTaieu 7522–7524)
            if (stolenLight ~= LIGHT_OF_ALTAIEU) then
                if (player:hasKeyItem(stolenLight)) then
                    player:delKeyItem(stolenLight);
                end
                player:addKeyItem(LIGHT_OF_ALTAIEU);
                player:messageSpecial(KEYITEM_OBTAINED, LIGHT_OF_ALTAIEU);
            end
            player:setVar("PromathiaStatus",0);
            player:completeMission(COP,THE_WARRIOR_S_PATH);
            player:addMission(COP,GARDEN_OF_ANTIQUITY);
            player:addTitle(SEEKER_OF_THE_LIGHT);
            player:setVar("SagheeraInteractions", 7);
        elseif (player:getCurrentMission(COP) == GARDEN_OF_ANTIQUITY) then
            -- Valhalla: grant LIGHT_OF_ALTAIEU on first Garden entry
            player:setVar("PromathiaStatus",1);
            player:addKeyItem(LIGHT_OF_ALTAIEU);
            player:messageSpecial(KEYITEM_OBTAINED,LIGHT_OF_ALTAIEU);
            player:addTitle(SEEKER_OF_THE_LIGHT);
        end
    elseif (csid == 0x00A5) then
        -- LSB CS 165: return Prishe's amulet (708); TextID RETURN_AMULET_TO_PRISHE needs Claude if distinct
        if (player:hasKeyItem(MYSTERIOUS_AMULET_PRISHE)) then
            player:delKeyItem(MYSTERIOUS_AMULET_PRISHE);
        end
        player:setVar("PromathiaStatus",0);
        player:completeMission(COP,WHEN_ANGELS_FALL);
        player:addMission(COP,DAWN);
    elseif (csid == 0x00A7) then        
        player:setVar("PromathiaStatus",1);
    end
end;    
