-----------------------------------
-- Area: Bastok Mines
-- NPC:  Gate: Chocobo Circuit
-- Teleports to Chocobo Circuit (zone 70)
-- Ported from LSB ee1f794 scripts/zones/Bastok_Mines/npcs/Gate_Chocobo_Circuit.lua
-- CSID 566 and destination coords from that LSB script (client DAT / capture).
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
    player:startEvent(566);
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
    if (csid == 566 and option == 1) then
        player:setPos(-509.802, 0.0, -528.48, 32, 70);
    end
end;
