-----------------------------------
-- Area: Jugner Forest [S]
-- NPC:  _2a5 (Wooden Gate)
-- Teleports to La Vaule [S]
-- Ported from LSB ee1f794 scripts/zones/Jugner_Forest_[S]/npcs/_2a5.lua
-- !pos -200 -10.965 -511.129 82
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
    if (option == 1) then
        -- ZONE_LA_VAULE_S = 85 (src/map/zone.h)
        player:setPos(231.029, -0.083, 19.975, 128, 85);
    end
end;
