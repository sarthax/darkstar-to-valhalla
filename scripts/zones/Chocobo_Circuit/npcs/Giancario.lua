-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Giancario (betting counter 5, npc 17064074)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 5);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 5);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 5);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 5);
end;
