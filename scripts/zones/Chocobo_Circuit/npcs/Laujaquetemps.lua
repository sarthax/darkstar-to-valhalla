-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Laujaquetemps (betting counter 1, npc 17064070)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 1);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 1);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 1);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 1);
end;
