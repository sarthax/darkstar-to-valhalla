-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Fhaht_Beablrucch (betting counter 3, npc 17064072)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
    circuit.onCounterTrade(player, npc, trade, 3);
end;

function onTrigger(player,npc)
    circuit.onCounterTrigger(player, 3);
end;

function onEventUpdate(player,csid,option)
    circuit.onCounterEventUpdate(player, csid, option, 3);
end;

function onEventFinish(player,csid,option)
    circuit.onCounterEventFinish(player, csid, option, 3);
end;
