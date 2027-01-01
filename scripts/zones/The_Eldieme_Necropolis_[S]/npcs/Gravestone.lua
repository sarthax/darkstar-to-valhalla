-----------------------------------
-- Area: The Eldieme Necropolis [S]
--  NPC: Gravestone
-- Default action, as in LandSandBoat
-----------------------------------

local NAMES_CARVED_ON_STONE = 7598; -- The names of the deceased in this area are carved upon the stone.

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:messageSpecial(NAMES_CARVED_ON_STONE);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
