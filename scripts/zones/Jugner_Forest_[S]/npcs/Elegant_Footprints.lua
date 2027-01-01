-----------------------------------
-- Area: Jugner Forest [S]
--  NPC: Elegant_Footprints
-- Default action, as in LandSandBoat
-----------------------------------

local ELEGANT_FOOTPRINTS = 8391; -- You see numerous sets of elegant footprints.

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:messageSpecial(ELEGANT_FOOTPRINTS);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
