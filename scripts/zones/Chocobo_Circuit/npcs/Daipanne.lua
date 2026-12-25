-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Daipanne (betting counter 20, npc 17064089)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 20);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 20);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 20);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 20);
end;
