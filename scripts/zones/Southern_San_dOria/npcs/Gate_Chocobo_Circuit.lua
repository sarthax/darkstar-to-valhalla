-----------------------------------
-- Area: Southern San d'Oria
-- NPC:  Gate: Chocobo Circuit
-- Teleports to Chocobo Circuit (zone 70)
-- Ported from LSB ee1f794 scripts/zones/Southern_San_dOria/npcs/Gate_Chocobo_Circuit.lua
-- CSID 882 and destination coords from that LSB script (client DAT / capture).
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
    player:startEvent(882);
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
    if (csid == 882 and option == 1) then
        player:setPos(-488.574, 0.0, -371.233, 128, 70);
    end
end;
