-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Roman (betting counter 13, npc 17064082)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 13);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 13);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 13);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 13);
end;
