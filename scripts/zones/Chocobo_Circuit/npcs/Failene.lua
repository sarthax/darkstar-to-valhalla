-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Failene (betting counter 4, npc 17064073)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 4);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 4);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 4);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 4);
end;
