-----------------------------------
-- Area: Mamook
-- NPC:  _1t0 (Mahogany Door)
-- Teleport landing spot; returns to Jade Sepulcher
-- Ported from LSB ee1f794 Mahogany_Door.lua; npc_list name is _1t0
-- !pos 420.000 19.939 520.000 65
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
    player:startEvent(220);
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
    if (csid == 220 and option == 1) then
        -- ZONE_JADE_SEPULCHER = 67 (src/map/zone.h)
        player:setPos(260.033, 8.512, -236.031, 192, 67);
    end
end;
