-----------------------------------
-- Area: Sauromugue Champaign [S]
-- NPC:  _2q6 (Ebon Door)
-- Teleports to Garlaige Citadel [S]
-- Ported from LSB ee1f794 scripts/zones/Sauromugue_Champaign_[S]/npcs/_2q6.lua
-- !pos -103.959 -26 -416.869 98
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
        -- ZONE_GARLAIGE_CITADEL_S = 164 (src/map/zone.h)
        player:setPos(-300, -12.08, 157, 64, 164);
    end
end;
