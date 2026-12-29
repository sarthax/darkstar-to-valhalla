-----------------------------------
-- Area: Port Jeuno
-- NPC:  Gate: Chocobo Circuit
-- Teleports to Chocobo Circuit (zone 70)
-- Ported from LSB ee1f794 scripts/zones/Port_Jeuno/npcs/Gate_Chocobo_Circuit.lua
-- CSID 319 and destination coords from that LSB script (client DAT / capture).
-- Zone id 70 = ZONE_CHOCOBO_CIRCUIT (src/map/zone.h).
-----------------------------------

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    player:startEvent(319);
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
    if (csid == 319 and option == 1) then
        player:setPos(-339.852, 0.0, -308.471, 192, 70);
    end
end;
