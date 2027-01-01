-----------------------------------
-- Area: Southern San dOria [S]
--  NPC: FeldrautteIRouhent1
-- Default action, as in LandSandBoat
-----------------------------------

local KINGDOMS_DEFEAT = 11796; -- The Kingdom's defeat at Jugner still stings. To avenge the souls of those lost o

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    player:showText(npc, KINGDOMS_DEFEAT);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
