-----------------------------------
-- Area: Meriphataud_Mountains_[S]
--  NPC: Iron_Portcullis
-- Type: Zone door
-----------------------------------

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    player:startEvent(104);
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option)
    if (csid == 104 and option == 1) then
        player:setPos(-239.447, 0.25, -19.98, 0, 99); -- Castle Oztroja [S]
    end
end;
