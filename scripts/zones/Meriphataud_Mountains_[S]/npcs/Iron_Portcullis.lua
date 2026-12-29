-----------------------------------
-- Area: Meriphataud Mountains [S]
-- NPC:  Iron_Portcullis
-- Teleports to Castle Oztroja [S]
-- Ported from LSB ee1f794
-- !pos 736.952 -34.000 -39.999 97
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
    player:startEvent(104);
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
    if (csid == 104 and option == 1) then
        -- ZONE_CASTLE_OZTROJA_S = 99 (src/map/zone.h)
        player:setPos(-239.447, 0.25, -19.98, 0, 99);
    end
end;
