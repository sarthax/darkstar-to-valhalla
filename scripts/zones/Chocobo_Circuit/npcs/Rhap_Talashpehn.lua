-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Rhap_Talashpehn (betting counter 15, npc 17064084)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 15);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 15);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 15);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 15);
end;
