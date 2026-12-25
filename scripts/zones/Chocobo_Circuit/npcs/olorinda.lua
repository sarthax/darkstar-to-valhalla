-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: olorinda (tote board, npc 17064090, event 333)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    circuit.onTrigger(player, 333);
end;

function onEventUpdate(player,csid,option)
    if (csid == 333) then
        circuit.onEventUpdate(player, option);
    end;
end;

function onEventFinish(player,csid,option)
end;
