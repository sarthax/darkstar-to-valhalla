-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Cadwyn (betting counter 2, npc 17064071)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 2);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 2);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 2);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 2);
end;
