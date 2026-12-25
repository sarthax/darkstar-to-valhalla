-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Urbano (tote board, npc 17064094, event 337)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    circuit.onTrigger(player, 337);
end;

function onEventUpdate(player,csid,option)
    if (csid == 337) then
        circuit.onEventUpdate(player, option);
    end;
end;

function onEventFinish(player,csid,option)
end;
