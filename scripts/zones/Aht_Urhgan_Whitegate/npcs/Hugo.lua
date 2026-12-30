-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC:  Hugo
-- Type: Merry Map Marker
-- Ported from LSB ee1f794
-- !pos -81.001 0.000 -68.500 50
-----------------------------------
require("scripts/globals/keyitems");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- MAP_OF_AL_ZAHBI = 1856 (scripts/globals/keyitems.lua)
    if (player:hasKeyItem(MAP_OF_AL_ZAHBI)) then
        player:startEvent(5065);
    else
        player:startEvent(5066);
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
end;
