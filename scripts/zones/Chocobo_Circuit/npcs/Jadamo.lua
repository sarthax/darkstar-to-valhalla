-----------------------------------
-- Area: Chocobo_Circuit
--  NPC: Jadamo (tote board, npc 17064092, event 335)
-----------------------------------
local circuit = dofile("scripts/globals/chocobo_racing/circuit.lua");

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    circuit.onTrigger(player, 335);
end;

function onEventUpdate(player,csid,option)
    if (csid == 335) then
        circuit.onEventUpdate(player, option);
    end;
end;

function onEventFinish(player,csid,option)
end;
