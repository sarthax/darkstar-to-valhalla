-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Lengussant (betting counter 11, npc 17064080)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 11);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 11);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 11);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 11);
end;
