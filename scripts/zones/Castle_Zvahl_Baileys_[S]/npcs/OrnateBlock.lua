-----------------------------------
-- Area: Castle Zvahl Baileys [S]
--  NPC: OrnateBlock
-- Default action, as in LandSandBoat
-----------------------------------

local NOTHING_OUT_OF_ORDINARY = 6402; -- There is nothing out of the ordinary here.

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
