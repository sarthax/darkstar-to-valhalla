-----------------------------------
-- Area: Rolanberry Fields [S]
-- NPC:  _2j9 (Sturdy Door)
-- Teleports to Crawler's Nest [S]
-- Ported from LSB ee1f794 scripts/zones/Rolanberry_Fields_[S]/npcs/_2j9.lua
-- !pos -379.508 -30.299 -781.057 91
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
    player:startEvent(103);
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
    if (csid == 103 and option == 1) then
        -- ZONE_CRAWLERS_NEST_S = 171 (src/map/zone.h)
        player:setPos(0, 0, 0, 0, 171);
    end
end;
