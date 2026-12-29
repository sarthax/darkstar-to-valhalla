-----------------------------------
-- Area: Quicksand Caves
-- NPC:  Fountain of Kings
-- !pos 567 18 -939 208
-----------------------------------
package.loaded["scripts/zones/Quicksand_Caves/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Quicksand_Caves/TextIDs");
require("scripts/globals/missions");
require("scripts/globals/keyitems");

-- mob_spawn_points: 17629185 = Valor, 17629186 = Honor
local VALOR = 17629185;
local HONOR = 17629186;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    if (player:getCurrentMission(SANDORIA) == COMING_OF_AGE and player:getVar("MissionStatus") == 2) then
        local honorAction = GetMobAction(HONOR);
        local valorAction = GetMobAction(VALOR);
        -- Spawn only when both are down (LSB 8_1_Coming_of_Age)
        if ((honorAction == 0 or (honorAction >= 21 and honorAction <= 23))
            and (valorAction == 0 or (valorAction >= 21 and valorAction <= 23))) then
            SpawnMob(HONOR);
            SpawnMob(VALOR);
        else
            player:messageSpecial(POOL_OF_WATER);
        end
    elseif (player:getCurrentMission(SANDORIA) == COMING_OF_AGE and player:getVar("MissionStatus") == 3) then
        if (player:hasKeyItem(DROPS_OF_AMNIO) == false) then
            player:addKeyItem(DROPS_OF_AMNIO);
            player:messageSpecial(KEYITEM_OBTAINED,DROPS_OF_AMNIO);
        else
            player:messageSpecial(POOL_OF_WATER);
        end
    else
        player:messageSpecial(POOL_OF_WATER);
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
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;
