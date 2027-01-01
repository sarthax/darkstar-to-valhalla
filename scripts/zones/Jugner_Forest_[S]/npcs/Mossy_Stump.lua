-----------------------------------
-- Area: Jugner Forest [S]
--  NPC: Mossy_Stump
-- Default action, as in LandSandBoat
-----------------------------------

local NO_RESPONSE = 8527; -- There is no response...

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:messageSpecial(NO_RESPONSE);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
