-----------------------------------
-- Area: Castle Zvahl Keep [S]
--  NPC: qm
-- Default action, as in LandSandBoat
-----------------------------------

local NOTHING_OUT_OF_ORDINARY = 7318; -- You find nothing out of the ordinary.

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
