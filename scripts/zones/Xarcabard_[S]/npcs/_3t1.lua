-----------------------------------
-- Area: Xarcabard [S]
-- NPC:  _3t1 (Zvahl Portcullis)
-- Teleports to Castle Zvahl Baileys [S]
-- Ported from LSB ee1f794 scripts/zones/Xarcabard_[S]/npcs/_3t1.lua
-- npc_list pos -422.000 -46.250 20.000 (zone 137)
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
    -- TODO: Verify if there is a minimum mission required to enter this zone.
    player:startEvent(29);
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
    if (csid == 29 and option == 1) then
        -- ZONE_CASTLE_ZVAHL_BAILEYS_S = 138 (src/map/zone.h)
        player:setPos(412.024, -12, -20.047, 128, 138);
    end
end;
