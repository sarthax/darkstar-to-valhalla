-----------------------------------
-- Area: Windurst Woods
-- NPC:  Gate: Chocobo Circuit
-- Teleports to Chocobo Circuit (zone 70)
-- Ported from LSB ee1f794 scripts/zones/Windurst_Woods/npcs/Gate_Chocobo_Circuit.lua
-- CSID 795 and destination coords from that LSB script (client DAT / capture).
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
    player:startEvent(795);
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
    if (csid == 795 and option == 1) then
        player:setPos(-135.987, 0.0, -527.613, 64, 70);
    end
end;
