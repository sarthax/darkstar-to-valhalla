-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Sudha_Rhilimanyme (betting counter 7, npc 17064076)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 7);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 7);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 7);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 7);
end;
