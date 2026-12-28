-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Maleroune (betting counter 14, npc 17064083)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 14);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 14);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 14);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 14);
end;
