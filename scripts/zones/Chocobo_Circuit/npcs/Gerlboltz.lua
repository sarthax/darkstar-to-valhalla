-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Gerlboltz (betting counter 16, npc 17064085)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 16);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 16);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 16);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 16);
end;
