-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Olega (betting counter 10, npc 17064079)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 10);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 10);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 10);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 10);
end;
