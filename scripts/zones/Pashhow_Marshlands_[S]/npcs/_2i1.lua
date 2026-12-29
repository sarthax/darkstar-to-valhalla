-----------------------------------
-- Area: Pashhow Marshlands [S]
-- NPC:  _2i1 (Corroded Gate)
-- Teleports to Beadeaux [S]
-- Ported from LSB ee1f794 Corroded_Gate.lua; npc_list name is _2i1
-- !pos 540.514 22.296 -352.328 90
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
    player:startEvent(102);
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
    if (csid == 102 and option == 1) then
        -- ZONE_BEADEAUX_S = 92 (src/map/zone.h)
        player:setPos(-297.365, 1.7, 96.049, 0, 92);
    end
end;
