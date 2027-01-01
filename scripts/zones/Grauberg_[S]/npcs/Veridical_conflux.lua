-----------------------------------
-- Area: Grauberg [S]
--  NPC: Veridical_conflux
-- Default action, as in LandSandBoat
-----------------------------------

local MYSTERIOUS_COLUMN_ROTATES = 8362; -- A mysterious column of floating stones rotates hypnotically before you.

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:messageSpecial(MYSTERIOUS_COLUMN_ROTATES);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
