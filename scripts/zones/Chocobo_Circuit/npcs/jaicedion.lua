-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: jaicedion (tote board, npc 17064093, event 336)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    circuit.onTrigger(player, 336);
end;

function onEventUpdate(player,csid,option)
    if (csid == 336) then
        circuit.onEventUpdate(player, option);
    end;
end;

function onEventFinish(player,csid,option)
end;
