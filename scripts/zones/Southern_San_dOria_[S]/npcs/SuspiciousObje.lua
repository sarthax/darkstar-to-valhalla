-----------------------------------
-- Area: Southern San dOria [S]
--  NPC: SuspiciousObje
-- Default action, as in LandSandBoat
-----------------------------------

local NOTHING_OUT_OF_ORDINARY = 11740; -- You find nothing out of the ordinary.

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:showText(npc, NOTHING_OUT_OF_ORDINARY);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
