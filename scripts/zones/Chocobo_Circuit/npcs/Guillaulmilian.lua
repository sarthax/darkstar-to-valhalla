-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Guillaulmilian (betting counter 19, npc 17064088)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 19);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 19);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 19);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 19);
end;
