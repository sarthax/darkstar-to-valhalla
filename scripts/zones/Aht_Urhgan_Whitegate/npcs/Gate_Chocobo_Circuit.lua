-----------------------------------
-- Area: Aht Urhgan Whitegate
-- NPC:  Gate: Chocobo Circuit
-- Teleports to Chocobo Circuit (zone 70)
-- Ported from LSB ee1f794 scripts/zones/Aht_Urhgan_Whitegate/npcs/Gate_Chocobo_Circuit.lua
-- CSID 132 and destination coords from that LSB script (client DAT / capture).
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
    player:startEvent(132);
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
    if (csid == 132 and option == 1) then
        player:setPos(-149.9, 0.0, -386.394, 192, 70);
    end
end;
