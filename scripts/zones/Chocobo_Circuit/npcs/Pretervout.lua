-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Pretervout (betting counter 6, npc 17064075)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 6);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 6);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 6);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 6);
end;
