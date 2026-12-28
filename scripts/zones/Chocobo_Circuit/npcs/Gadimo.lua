-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Gadimo (betting counter 17, npc 17064086)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 17);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 17);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 17);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 17);
end;
