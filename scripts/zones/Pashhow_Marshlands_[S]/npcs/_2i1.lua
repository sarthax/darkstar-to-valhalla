-----------------------------------
-- Area: Pashhow_Marshlands_[S]
--  NPC: _2i1 (Corroded Gate)
-- Type: Zone door
-----------------------------------

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    player:startEvent(102);
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 102 and option == 1) then
        player:setPos(-297.365, 1.7, 96.049, 0, 92); -- Beadeaux [S]
    end
end;
