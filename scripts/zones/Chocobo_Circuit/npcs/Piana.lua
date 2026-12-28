-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Piana (betting counter 18, npc 17064087)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 18);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 18);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 18);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 18);
end;
