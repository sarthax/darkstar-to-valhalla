-----------------------------------
-- Area: Chocobo Circuit
--  NPC: Makrena-Rukrena
-- Grandstand spectator
-----------------------------------
require("scripts/globals/chocobo_racing/spectators");

function onSpawn(npc)
    chocoboSpectators.onSpawn(npc);
end;

function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
    chocoboSpectators.onTrigger(player, npc);
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option,npc)
    chocoboSpectators.onEventFinish(player, npc);
end;
