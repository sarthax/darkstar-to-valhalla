-----------------------------------
-- Area: Windurst Waters
-- NPC:  Shasha
-- Nonstandard moving NPC
-- Ported from LSB ee1f794 path nodes
-----------------------------------
require("scripts/globals/pathfind");

local path =
{
    -209.084, -3.250, -100.559,
    -205.729, -3.108, -98.984,
    -208.634, -3.250, -96.121,
};

-----------------------------------
-- onSpawn
-----------------------------------

function onSpawn(npc)
    npc:initNpcAi();
    npc:setPos(pathfind.first(path));
    onPath(npc);
end;

-----------------------------------
-- onPath
-----------------------------------

function onPath(npc)
    pathfind.patrol(npc, path);
end;

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
end;
