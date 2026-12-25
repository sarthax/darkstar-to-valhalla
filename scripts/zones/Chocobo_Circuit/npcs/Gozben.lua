-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Gozben (betting counter 8, npc 17064077)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 8);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 8);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 8);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 8);
end;
