-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Uhko_Rolinzoh (tote board, npc 17064091, event 334)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    circuit.onTrigger(player, 334);
end;

function onEventUpdate(player,csid,option)
    if (csid == 334) then
        circuit.onEventUpdate(player, option);
    end;
end;

function onEventFinish(player,csid,option)
end;
