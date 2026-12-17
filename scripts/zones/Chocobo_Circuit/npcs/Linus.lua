-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Linus (betting counter 9, npc 17064078)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 9);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 9);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 9);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 9);
end;
