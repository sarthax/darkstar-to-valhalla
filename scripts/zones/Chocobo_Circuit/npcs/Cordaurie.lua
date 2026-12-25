-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Cordaurie (betting counter 12, npc 17064081)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 12);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 12);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 12);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 12);
end;
